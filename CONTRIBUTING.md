# MAxO curation guide

This guide is for everyone who edits MAxO. To request a term, open an issue on the [tracker](https://github.com/monarch-initiative/MAxO/issues).

## Before you start

1. Pull the latest `master` before you open the ontology in Protege. If you edit an old copy, you will get conflicts that are hard to resolve.
2. Make sure you have an ID range in [`src/ontology/maxo-idranges.owl`](src/ontology/maxo-idranges.owl) and that Protege is set up to use it. Only use IDs in your own range.
3. Install [Docker](https://www.docker.com/get-docker). You need it to run the QC.

## Which file to edit

All terms are edited in `src/ontology/maxo-edit.owl`. MAxO no longer uses DOSDP patterns or the maxo-in-progress Google Sheet.

Some older obsolete terms are in `src/templates/obsolete.tsv` and `src/templates/replaced.tsv`.

Do not edit these files by hand, they are generated:

- `maxo.owl`, `maxo.obo`, `maxo.json` and the other release files in the top level directory
- everything in `src/ontology/components/`, `src/ontology/imports/` and `src/ontology/reports/`
- `src/ontology/Makefile` (custom rules go in `src/ontology/maxo.Makefile`)

## Adding a term

First check that the term does not exist yet. Search for the label AND for likely synonyms: "spine CT" already existed as a synonym of "CT of the vertebral column".

| Field | Property | Required | Notes |
|---|---|---|---|
| Label | `rdfs:label` | yes | Unique, one per term |
| Definition | `IAO:0000115` | yes | Unique, one per term. Add the source as a `hasDbXref` on the definition, preferably a PMID (`PMID:26451605`). Write IDs with a prefix and web pages as full URLs, both as text. Only ORCIDs are IRIs |
| Parent | `SubClassOf` | yes | The most specific MAxO term that is always true for the new term |
| Synonyms | `hasExactSynonym`, `hasBroadSynonym`, `hasNarrowSynonym`, `hasRelatedSynonym` | no | Must not repeat the label, or be the label or exact synonym of another term. For abbreviations, add the synonym type `OMO:0003000` |
| Creator | `dcterms:creator` | yes | Your ORCID as an IRI (`https://orcid.org/0000-...`) |
| Date | `dcterms:date` | yes | `xsd:dateTime`, e.g. `2026-12-29T08:25:49Z` |
| Comment | `rdfs:comment` | no | Usage notes. The definition does not go here |

A good definition says what kind of action it is and what makes it different from its siblings, e.g. "A quantitative measurement of the amount of cystine within white blood cells."

## Obsoleting a term

Never delete a term that was in a release, and never reuse its ID. A term that was not released yet can be deleted.

To merge a term into another one (the replacement):

1. On the replacement, add the ID of the old term as `hasAlternativeId` (`MAXO:0000876`). Move over the label and synonyms of the old term as synonyms, if they are correct.
2. Move the children of the old term to the replacement.
3. On the old term, remove the definition, the synonyms, the parents and the logical definition.
4. Change its label to "obsolete ..." (e.g. "obsolete folate measurement").
5. Add `owl:deprecated` with the value `true` (type `xsd:boolean`).
6. Add `term replaced by` (`IAO:0100001`) with the ID of the replacement (`MAXO:0000844`).

If there is no replacement, do steps 3 to 5 and explain why in the issue.

## Running the QC

Always run the QC before you push:

```sh
cd src/ontology
sh maxo-qc.sh
```

It ends with `MAXO QUALITY CONTROL: PASSED` if everything is ok. Otherwise look for the lines with `ERROR` in the output. The common ones:

| Error | What to do |
|---|---|
| `duplicate_label`, `duplicate_exact_synonym`, `duplicate_label_synonym` | The term probably exists already. Use the existing one, or fix the synonym |
| `missing_definition` | Add a definition (`IAO:0000115`, not a comment) |
| `missing_superclass` | Add a parent, or fix the logical definition so that the reasoner finds one |
| `misused_obsolete_label` | The label starts with "obsolete", but `owl:deprecated` is missing |
| `missing_obsolete_label` | The term is deprecated, but the label does not start with "obsolete" |
| `deprecated_class_reference` | An obsolete term still has a parent, a child or a logical definition |

The QC also checks the metadata against a [LinkML schema](src/schema/maxo_schema.yaml) (e.g. the format of xrefs, dates and ORCIDs). The errors, with the term IDs, are in `src/ontology/reports/maxo-linkml-validation.txt`. Warnings do not fail the QC.

The QC rebuilds files in `src/ontology/components/` and `src/ontology/reports/`. Do not commit those changes. To undo them:

```sh
git restore src/ontology/components src/ontology/reports
```

## Submitting your changes

1. Work on a branch and open a pull request against `master`. Mention the issue it fixes (`Fixes #123`).
2. Look at the diff before you commit. It should only have the terms you changed.
3. Merge when the QC on GitHub passes.
4. Pull `master` again before your next edit.
