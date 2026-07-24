# Blind Source Separation of Audio Signals Using FastICA

MATLAB project for separating independent audio sources from multichannel mixtures using **Independent Component Analysis (ICA)** and the **FastICA algorithm**.

The project is based on a university assignment in biomedical signal processing and has been reorganised as a reproducible portfolio repository. The original teaching recordings have been replaced with synthetically generated signals that can be shared and executed without privacy or copyright restrictions.

## Project overview

Blind Source Separation aims to recover unknown source signals from a set of observed mixtures without having direct access to the original mixing process.

This repository demonstrates the complete workflow:

1. Generation of three independent synthetic audio signals.
2. Combination of the sources through a predefined mixing matrix.
3. Addition of controlled Gaussian noise.
4. Estimation of the independent components using FastICA.
5. Automatic matching between the estimated and original sources.
6. Correction of the permutation and sign ambiguities inherent to ICA.
7. Evaluation using cross-correlation.
8. Export of figures and recovered audio signals.

## Synthetic demonstration

The reproducible demonstration uses three freely generated signals:

* A synthetic traditional telephone ringtone.
* A frequency-modulated chirp-like signal.
* An original synthetic melody.

These signals replace the recordings supplied through the university's virtual campus for the original assignment.

## Repository structure

```text
blind-source-separation-fastica-matlab/
├── README.md
├── LICENSE
├── .gitignore
├── data/
│   └── README.md
├── src/
│   └── run_demo.m
├── external/
│   └── fastica/
│       ├── README.md
│       ├── Contents.m
│       ├── fastica.m
│       ├── fpica.m
│       ├── icaplot.m
│       ├── pcamat.m
│       ├── remmean.m
│       └── whitenv.m
└── results/
    ├── figures/
    └── separated-audio/
```

The `results` directories are created automatically when the demonstration is executed.

## Running the project

### Requirements

* MATLAB
* The FastICA files bundled in `external/fastica/`

No original audio recordings are required to run the synthetic demonstration.

### Execution

Clone or download the repository, open it in MATLAB and execute:

```matlab
run(fullfile('src', 'run_demo.m'))
```

The script automatically:

* Adds the FastICA dependency to the MATLAB path.
* Generates the synthetic sources.
* Creates the observed mixtures.
* Applies FastICA.
* Matches the recovered components with their corresponding sources.
* Displays the correlation results.
* Saves the main figure in `results/figures/`.
* Saves generated and recovered audio locally in `results/separated-audio/`.

Generated audio files are excluded from version control.

## Results

The synthetic demonstration successfully recovered the three independent sources from their noisy linear mixtures.

![Original, mixed and recovered audio sources](results/figures/source-separation-demo.png)

The absolute correlation matrix obtained during validation was:

```text
          IC 1      IC 2      IC 3
Source 1  0.9990    0.0001    0.0057
Source 2  0.0023    0.9997    0.0097
Source 3  0.0664    0.0102    0.9972
```

After automatic component matching, the recovered sources achieved the following absolute correlations with their corresponding references:

* Synthetic telephone ringtone: **0.9990**
* Chirp-like signal: **0.9997**
* Original synthetic melody: **0.9972**

All three recovered components therefore showed a correlation greater than **0.997** with their original source.

The small off-diagonal values indicate that each estimated component primarily represents one independent source, with limited interference from the others.

The estimated mixing matrix does not need to match the original matrix numerically because ICA preserves unavoidable scale, sign and permutation ambiguities.

## ICA ambiguities

Independent Component Analysis cannot intrinsically determine the original order, scale or sign of the recovered components.

The demonstration therefore:

* Normalises each recovered component.
* Tests every possible component permutation.
* Selects the ordering with the highest total absolute correlation.
* Corrects the sign of each component using its signed correlation with the corresponding source.

This matching stage is possible because the synthetic demonstration has access to the original reference signals. In a real blind source separation problem, additional domain knowledge would be required to interpret the recovered components.

## Original academic project

The original assignment analysed three audio sources provided exclusively for teaching purposes:

* A voice recording.
* A traditional telephone ringtone.
* A copyrighted musical fragment.

A multichannel recording containing their superposition was also provided.

These files are not included in the repository because they were distributed through a restricted university platform and contain personal or copyrighted material. Further information is available in [`data/README.md`](data/README.md).

## Improvements over the original assignment

The portfolio version introduces several improvements:

* Fully reproducible synthetic input signals.
* A common sampling frequency for every source.
* Deterministic noise generation using a fixed random seed.
* Clear separation between original and third-party code.
* Automatic folder and output creation.
* Automatic component matching and sign correction.
* More descriptive variable names.
* Removal of dependencies on private teaching material.
* Explicit documentation of data restrictions and licensing.

## Authors

The original academic project was jointly developed by:

* **Miguel Martín Domínguez** — [@miguel-martindominguez](https://github.com/miguel-martindominguez)
* **Adriana Moreno Naranjo**

Both authors should be credited when referring to the original university work.

The later repository restructuring, synthetic demonstration and portfolio documentation were prepared as a professional adaptation of that joint project.

## Third-party software

This repository includes selected source files from **FastICA 2.5 for MATLAB**, originally developed by:

* Hugo Gävert
* Jarmo Hurri
* Jaakko Särelä
* Aapo Hyvärinen

The FastICA files are stored separately in `external/fastica/` and retain their original authorship and licensing information.

## License

This repository is distributed under the **GNU General Public License v2.0**.

The bundled FastICA dependency is third-party software distributed under the GNU General Public License version 2 or any later version. See [`external/fastica/README.md`](external/fastica/README.md) for attribution details.

## Project status

The reproducible demonstration has been successfully executed and validated in MATLAB. The generated results confirm that FastICA accurately recovers the three synthetic source signals.
