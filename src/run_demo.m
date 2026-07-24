%% Blind Source Separation Demo Using FastICA
%
% This script generates three synthetic audio sources, combines them into
% three observed mixtures and recovers the original signals using FastICA.
%
% Academic project originally developed by:
%   Miguel Martin Dominguez
%   Adriana Moreno Naranjo
%
% The synthetic demonstration replaces the private teaching audio used in
% the original university assignment.

clear;
clc;
close all;

%% Repository paths

scriptPath = fileparts(mfilename('fullpath'));
repositoryRoot = fileparts(scriptPath);

fasticaPath = fullfile(repositoryRoot, 'external', 'fastica');
figuresPath = fullfile(repositoryRoot, 'results', 'figures');
audioResultsPath = fullfile( ...
    repositoryRoot, 'results', 'separated-audio');

if ~isfile(fullfile(fasticaPath, 'fastica.m'))
    error([ ...
        'FastICA was not found. Expected location: ', ...
        fullfile(fasticaPath, 'fastica.m') ...
    ]);
end

addpath(fasticaPath);

if ~exist(figuresPath, 'dir')
    mkdir(figuresPath);
end

if ~exist(audioResultsPath, 'dir')
    mkdir(audioResultsPath);
end

%% Configuration

rng(42);

sampleRate = 16000;
durationSeconds = 8;
time = 0:(1 / sampleRate):(durationSeconds - 1 / sampleRate);

numberOfSources = 3;

%% Generate synthetic sources

% Source 1: synthetic traditional telephone ringtone
ringEnvelope = mod(floor(time / 0.4), 2) == 0;

telephoneSource = ringEnvelope .* ( ...
    sin(2 * pi * 440 * time) + ...
    0.7 * sin(2 * pi * 480 * time));

% Source 2: frequency-modulated chirp-like signal
initialFrequency = 150;
finalFrequency = 1800;
chirpRate = ...
    (finalFrequency - initialFrequency) / durationSeconds;

chirpPhase = 2 * pi * ( ...
    initialFrequency * time + ...
    0.5 * chirpRate * time.^2);

amplitudeEnvelope = ...
    0.4 + 0.6 * sin(2 * pi * 1.3 * time).^2;

chirpSource = amplitudeEnvelope .* sin(chirpPhase);

% Source 3: original synthetic melody
noteFrequencies = [ ...
    261.63, 329.63, 392.00, 523.25, ...
    392.00, 329.63, 293.66, 349.23, ...
    440.00, 587.33, 440.00, 349.23, ...
    329.63, 392.00, 523.25, 659.25];

noteDuration = durationSeconds / length(noteFrequencies);
melodySource = zeros(size(time));

for noteIndex = 1:length(noteFrequencies)

    noteStart = (noteIndex - 1) * noteDuration;
    noteEnd = noteIndex * noteDuration;

    noteMask = time >= noteStart & time < noteEnd;
    localTime = time(noteMask) - noteStart;

    frequency = noteFrequencies(noteIndex);

    noteEnvelope = sin(pi * localTime / noteDuration).^2;

    melodySource(noteMask) = noteEnvelope .* ( ...
        0.8 * sin(2 * pi * frequency * localTime) + ...
        0.2 * sin(2 * pi * 2 * frequency * localTime));
end

%% Normalise and organise the sources

originalSources = [
    normaliseSignal(telephoneSource);
    normaliseSignal(chirpSource);
    normaliseSignal(melodySource)
];

%% Create the observed mixtures

mixingMatrix = [
    1.0, 0.5, 0.8;
    0.6, 1.2, 0.4;
    0.3, 0.7, 1.1
];

noiseLevel = 0.01;

observedMixtures = ...
    mixingMatrix * originalSources + ...
    noiseLevel * randn(size(originalSources));

%% Apply FastICA

[estimatedSources, estimatedMixingMatrix, ...
    estimatedUnmixingMatrix] = fastica( ...
        observedMixtures, ...
        'numOfIC', numberOfSources, ...
        'g', 'tanh', ...
        'stabilization', 'off', ...
        'verbose', 'off', ...
        'displayMode', 'off');

for componentIndex = 1:numberOfSources
    estimatedSources(componentIndex, :) = normaliseSignal( ...
        estimatedSources(componentIndex, :));
end

%% Match estimated components with their original sources

correlationMatrix = zeros(numberOfSources);

for sourceIndex = 1:numberOfSources
    for componentIndex = 1:numberOfSources

        correlationValues = corrcoef( ...
            originalSources(sourceIndex, :), ...
            estimatedSources(componentIndex, :));

        correlationMatrix(sourceIndex, componentIndex) = ...
            abs(correlationValues(1, 2));
    end
end

possibleOrders = perms(1:numberOfSources);
orderScores = zeros(size(possibleOrders, 1), 1);

for orderIndex = 1:size(possibleOrders, 1)

    currentOrder = possibleOrders(orderIndex, :);
    currentScore = 0;

    for sourceIndex = 1:numberOfSources
        currentScore = currentScore + correlationMatrix( ...
            sourceIndex, currentOrder(sourceIndex));
    end

    orderScores(orderIndex) = currentScore;
end

[~, bestOrderIndex] = max(orderScores);
bestComponentOrder = possibleOrders(bestOrderIndex, :);

matchedSources = estimatedSources(bestComponentOrder, :);

% Correct the arbitrary sign produced by ICA
for sourceIndex = 1:numberOfSources

    signedCorrelation = corrcoef( ...
        originalSources(sourceIndex, :), ...
        matchedSources(sourceIndex, :));

    if signedCorrelation(1, 2) < 0
        matchedSources(sourceIndex, :) = ...
            -matchedSources(sourceIndex, :);
    end
end

%% Display numerical results

disp('Absolute correlation matrix:');
disp(correlationMatrix);

disp('Best estimated component order:');
disp(bestComponentOrder);

disp('Original mixing matrix:');
disp(mixingMatrix);

disp('Estimated mixing matrix:');
disp(estimatedMixingMatrix);

disp('Estimated unmixing matrix:');
disp(estimatedUnmixingMatrix);

%% Plot original, mixed and recovered signals

sourceNames = {
    'Synthetic telephone ringtone'
    'Chirp-like signal'
    'Original synthetic melody'
};

figureHandle = figure( ...
    'Name', 'Blind Source Separation Demo', ...
    'Position', [100, 100, 1400, 850]);

maximumDisplayedTime = 3;
displayMask = time <= maximumDisplayedTime;

for signalIndex = 1:numberOfSources

    subplot(numberOfSources, 3, 3 * signalIndex - 2);

    plot( ...
        time(displayMask), ...
        originalSources(signalIndex, displayMask));

    title(['Original: ', sourceNames{signalIndex}]);
    xlabel('Time [s]');
    ylabel('Amplitude');
    grid on;

    subplot(numberOfSources, 3, 3 * signalIndex - 1);

    plot( ...
        time(displayMask), ...
        observedMixtures(signalIndex, displayMask));

    title(['Observed mixture ', num2str(signalIndex)]);
    xlabel('Time [s]');
    ylabel('Amplitude');
    grid on;

    subplot(numberOfSources, 3, 3 * signalIndex);

    plot( ...
        time(displayMask), ...
        matchedSources(signalIndex, displayMask));

    title(['Recovered: ', sourceNames{signalIndex}]);
    xlabel('Time [s]');
    ylabel('Amplitude');
    grid on;
end

sgtitle('Blind Source Separation Using FastICA');

figureFile = fullfile( ...
    figuresPath, 'source-separation-demo.png');

exportgraphics(figureHandle, figureFile, 'Resolution', 200);

%% Save locally generated audio

for sourceIndex = 1:numberOfSources

    originalAudioFile = fullfile( ...
        audioResultsPath, ...
        sprintf('original-source-%d.wav', sourceIndex));

    recoveredAudioFile = fullfile( ...
        audioResultsPath, ...
        sprintf('recovered-source-%d.wav', sourceIndex));

    audiowrite( ...
        originalAudioFile, ...
        originalSources(sourceIndex, :)', ...
        sampleRate);

    audiowrite( ...
        recoveredAudioFile, ...
        matchedSources(sourceIndex, :)', ...
        sampleRate);
end

fprintf('\nDemo completed successfully.\n');
fprintf('Figure saved to:\n%s\n', figureFile);
fprintf('Generated audio saved locally to:\n%s\n', audioResultsPath);

%% Local function

function normalisedSignal = normaliseSignal(inputSignal)

    inputSignal = inputSignal - mean(inputSignal);

    maximumAmplitude = max(abs(inputSignal));

    if maximumAmplitude == 0
        normalisedSignal = inputSignal;
    else
        normalisedSignal = inputSignal / maximumAmplitude;
    end
end
