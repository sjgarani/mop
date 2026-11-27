# variants/

Each subfolder is one **variant** of the managed project, added as a git
submodule:

```sh
scripts/mop variant add main     https://example.com/acme/app.git --branch main
scripts/mop variant add v1-lts   https://example.com/acme/app.git --branch release/1.x
scripts/mop variant add customer https://git.example.org/customer/app-fork.git --branch prod
```

A variant is any line of the code that receives fixes on its own: a branch of
the same repository, a fork, or a different repository that shares history or
behavior. `.gitmodules` is the source of truth for URL and tracked branch.

Variants share one knowledge base (`openspec/specs/`, `knowledge/`), written
for the **primary** variant (`scripts/mop variant primary`).
`knowledge/variants.md` records only what each other variant does differently.

The commit recorded for each submodule says which code the knowledge in
`openspec/` and `knowledge/` was last checked against.

Clone with `git clone --recurse-submodules`, or run `scripts/mop sync` after a
plain clone.
