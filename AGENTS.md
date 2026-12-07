# Scope and authorization

- Add functionality only when the repository owner explicitly asks for it.
- Open a pull request or issue only when the repository owner explicitly asks
  for that action.

# Template-provided functionality

- **Use the template first.** Check the template as delivered, including its
  public APIs, configuration, and examples, before proposing custom behavior.
  Avoid adding code solely for unlikely or unobserved edge conditions.
- **Template copies.** Never edit a template copy. This includes shared
  libraries in `src/lib`, template tests and tools, vendored modules, the
  Makefile, and other files Copier maintains. Change Copier-managed files only
  by running Copier with the repository's answers.
- **Template updates.** Update the template only when the repository owner
  explicitly asks. Replace every template copy with the version delivered by the
  new template. Carry forward no local patches to those copies.
- **Provenance.** Each template-copy entry in `provenance/sources.json` must
  read `Unmodified copy`. An entry records provenance and grants no permission
  to edit the copy. Restore any changed copy from the pinned template. When no
  provenance manifest exists, compare against a fresh render of the pinned
  template with this repository's Copier answers.
- **Driver-specific needs.** Put adapters and other custom behavior in
  `src/group` or `drivers/light_group`, using the template's public API. If the
  stock template seems insufficient, explain the gap and its practical impact to
  the repository owner and wait for direction before adding a workaround or
  proposing an upstream change. The only adapter exception is a driver-side
  adapter.

# Release process

- Before pushing a release tag, confirm that it matches `VERSION` and is newer
  than every existing release. Run
  `python3 tools/release_version.py tag-version <tag> --check-history` for the
  current version scheme.
- Verify that the pinned template's workflow accepts the tag format before
  pushing. If the pinned version cannot build tags that match existing
  installations, wait for a tagged template with that support.
- Use a suffixed tag for a release candidate and verify the packaged driver on
  CORE5 before pushing a stable tag. Use a higher numeric version for stable.
  The stock release workflow publishes an unsuffixed tag as stable.
