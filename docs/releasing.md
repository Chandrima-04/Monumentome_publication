# Releasing and archiving

The repository follows [Semantic Versioning](https://semver.org/) for its tagged
states. For an analysis repository: MAJOR = a change to any published number or
figure, MINOR = new figures or analyses, PATCH = fixes that leave results unchanged.

1. Make sure `main` is green in CI and the `Render figures` workflow passes.
2. Update `CHANGELOG.md`: move items from *Unreleased* to the new version.
3. Update `version` and `date-released` in `CITATION.cff`, and `Version` in `DESCRIPTION`.
4. Tag: `git tag -a vX.Y.Z -m "vX.Y.Z"` and push the tag.
5. Create a GitHub release from the tag.
6. **Zenodo:** enable the repository once at <https://zenodo.org/account/settings/github/>.
   Every GitHub release is then archived with a DOI. Add the DOI to `CITATION.cff`
   (`identifiers`) and to the README.

The version matching the submitted manuscript should be tagged `v1.0.0` and
archived before publication.
