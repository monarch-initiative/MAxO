# Instructions for agents

MAxO is an OWL ontology managed with the Ontology Development Kit (ODK). Read the [curation guide](CONTRIBUTORS.md) before you change any term.

## Run the QC before every push

```sh
sh src/ontology/maxo-qc.sh
```

- Never push if it fails, or if you could not run it (it needs Docker). Report the errors instead.
- It has passed only if it exits with 0 and prints `MAXO QUALITY CONTROL: PASSED`.
- Do not get it to pass by changing `src/ontology/profile.txt`, the SPARQL checks or the script.
- Afterwards, undo the files it rebuilt: `git restore src/ontology/components src/ontology/reports`

## Editing

- Fetch and update from `master` first. `src/ontology/maxo-edit.owl` changes often.
- Edit terms only in `src/ontology/maxo-edit.owl`. Never edit generated files (see the curation guide).
- Keep `maxo-edit.owl` in OWL functional syntax and keep the diff to the terms you changed.
- Search labels and synonyms before you add a term.
- Do not invent IDs, PMIDs or ORCIDs. Use the ID range of the curator you work for, and only cite sources you have checked.
- Work on a branch and open a pull request. Do not push to `master`.
