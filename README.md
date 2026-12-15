# Baseline

A modern Vale configuration for a software repository, in one package:

| Files | Checked for |
| --- | --- |
| Markdown, MDX, AsciiDoc, reStructuredText, Org, LaTeX, Typst, text | Spelling, word choice and repeated words (Vale, with the [TechTerms](https://github.com/jdkato/techterms) dictionary), and the format's structure ([Markup](https://github.com/vale-cli/Markup)) |
| `README.md`, `CONTRIBUTING.md` | What a front page and a contributing guide owe a reader ([OpenSource](https://github.com/jdkato/opensource)) |
| `CHANGELOG.md` | The Keep a Changelog format ([Changelog](https://github.com/jdkato/changelog)) |
| `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `SKILL.md`, `.github/copilot-instructions.md` | Instructions an agent can follow ([Prompts](https://github.com/jdkato/prompts)) |
| Go, Java, Kotlin, C, C++, C#, JavaScript, TypeScript, Python, Ruby, Rust, PHP, Lua | The prose in comments, and Go doc, Javadoc and KDoc conventions ([Comments](https://github.com/jdkato/comments)) |
| Commit messages | Conventional Commits ([Commits](https://github.com/jdkato/commits)) |

Each package is pinned, so a Baseline release always installs the same rules.

## Install

```ini
StylesPath = .github/styles

Packages = https://github.com/vale-cli/vale-boilerplate/releases/download/v0.1.0/Baseline.zip
```

Then run `vale sync`, and add the StylesPath to `.gitignore`. To lint a
commit message, read it from stdin under the name Baseline gives it:

```sh
vale --path=COMMIT_EDITMSG < .git/COMMIT_EDITMSG
```

## Usage

Lint the repository with `vale .`. Add only what is your own on top.

### Make it yours

Some keys add to Baseline's and some replace them:

- **List keys add.** In a section with the same name as one of Baseline's,
  `BasedOnStyles` and `Vocab` add to its values: `[*.md]` with
  `BasedOnStyles = Google` runs Vale, markdownlint, rumdl and Google.
  `NONE` clears what came before.
- **Settings replace.** `MinAlertLevel = warning`, or `rumdl.ListItemSpacing = NO`
  in a section, wins over Baseline.
- **The last matching section sets the styles.** For any one file, the last
  section that matches it sets `BasedOnStyles`. A section of your own, such as
  `[docs/**/*.md]`, replaces Baseline's styles for those files, so list all of
  them there.

Every `README.md` is held to the front-page rules, which suits a monorepo
with a README per package. Switch them off where a README is a note:

```ini
[scripts/**/README.md]
Readme.Install = NO
Readme.Usage = NO
```

### What it leaves off

markdownlint's line-length, inline-HTML and table-padding rules are off. How to
wrap, whether to write HTML, and how to pad a table are conventions a project
chooses, not mistakes. Hard tabs are flagged only outside code blocks.

## Contributing

Issues and pull requests are welcome. Run the tests before opening one:

```sh
./test.sh
```

`fixtures/project/` is linted and compared to `testdata/project.txt`;
`fixtures/clean/` must raise nothing. `./test.sh -u` rewrites the golden file.

## License

MIT. See [LICENSE](LICENSE).
