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

- Fetch tags with `git fetch --tags`, then use
  `git tag --list 'v*' | python3 tools/package.py next-tag` to choose the next
  numbered release tag. Add `--pre-release` for a release candidate. Verify the
  chosen tag with `python3 tools/package.py tag-version <tag>` before pushing.
- Use `make build` for local development. The template stamps today's date
  followed by `99`. For a development build with a release revision, use a
  numbered prerelease tag and let the template's CI stamp its numeric version.
- Use a suffixed tag for a release candidate and verify the packaged driver on
  CORE5 before pushing a stable tag. Use a higher numeric version for stable.
  The stock release workflow publishes an unsuffixed tag as stable.
