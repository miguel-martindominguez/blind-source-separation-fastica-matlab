# Audio Data

The original audio recordings used in the academic project are not included in this repository.

They were provided exclusively for educational purposes through the university's virtual campus and include:

* A voice recording supplied by the course instructor.
* A traditional telephone ringtone.
* A fragment of copyrighted music.
* A multichannel mixture containing the three previous sources.

These files are excluded to protect personal data and respect intellectual property rights.

## Expected local structure

Users with authorised access to the original teaching material may place the files locally inside:

```text
data/private/
├── sourcevoz.wav
├── sourceX.wav
├── sourceY.wav
└── mezcla_multicanal.wav
```

The `data/private/` directory is excluded from version control through the repository's `.gitignore`.

A fully reproducible demonstration using synthetically generated and freely distributable signals is included in this repository. Run [`src/run_demo.m`](../src/run_demo.m) in MATLAB to reproduce it without the original teaching recordings.
