# Notes for developers

## Build

This project is built using the `dune` build system.

Install dependencies with `opam` (or enter the Nix shell with `nix develop`).

```
opam install rocq-stdlib rocq-coinduction coq-ext-lib dune
```

Then `dune build` will compile the library, extras, tutorial (toy
compiler from Imp to Asm), examples, and tests.

```
dune build
```

To edit files interactively, first build a directory once to generate its
`_RocqProject`.

Other build targets (note all of them will build `theories` as a dependency):

```
dune build theories
dune build tutorial
dune build tests
dune build examples
dune build extra
```

Run tests (a bunch of extracted examples):

```
dune runtest
```

### Build the Documentation

#### 1. Basic Documention

Build the `coqdoc` generated html files by doing:

```
dune build @theories/doc
```

Then visit `_build/default/theories/ITree.html/toc.html` in your web browser.

#### 2. Prettier Documentation

[coqdocjs](https://github.com/coq-community/coqdocjs) adds some modern-looking
CSS and JS to coqdoc's output.

1. Download and unzip
  [coqdocjs-master.zip](https://github.com/coq-community/coqdocjs/archive/master.zip).

2. Create a link to the unzipped directory (or move the directory into this repo):

    ```
    ln -s path/to/coqdocjs-master coqdocjs
    ```

3. Add its header and footer to the `rocq.theory` stanza in `theories/dune`
   (do not commit this, since the build would then fail without `coqdocjs`):

    ```
    (rocqdoc_header ../coqdocjs/extra/header.html)
    (rocqdoc_footer ../coqdocjs/extra/footer.html)
    ```

4. Build the documentation and copy it, with the coqdocjs resources, to `html/`:

    ```
    dune build @theories/doc
    rm -rf html
    cp -r _build/default/theories/ITree.html html
    chmod -R u+w html
    cp -r coqdocjs/extra/resources html
    ```

Then visit `html/toc.html` in your web browser.

#### 3. Updating Github pages

**NOTE:** This explanation is out-of-date. The setup needs an update.

The documentation is stored in the `gh-pages` branch.
The recommended setup is to create a fresh clone in the `doc` directory.

```
git clone -b gh-pages git@github.com:DeepSpec/InteractionTrees doc
```

There is a script in that branch to update the documentation.

```
cd doc
sh ./update.sh
git add -u
git commit -m "Update"
```

It moves the documentation from the parent directory to where it should go,
in `doc/docs/master`.

## Library internal organization

We keep most theorems separated into `*Facts` modules, to allow
parallel compilation and to contain potential universe
inconsistencies, so the computational definitions may still be usable
for testing.

- `Basics`: General-purpose definitions not tied to interaction trees.

    + `Basics`: The `~>` notation and names of common monad transformers.
    + `Category`: A simple theory of categories, monoidal and iterative.

        * `CategoryOps`: Interfaces of operations to define categories.
        * `CategoryTheory`: Properties of categories.
        * `CategoryFacts`: General facts about categories.
	    * `CategoryFunctor`: Classes of functors.
	    * `CategorySub`: Definition of sub-categories.
        * `CategoryKleisli`: Kleisli categories (for monads in the category of functions).
        * `CategoryKleisliFacts`

    + `Function`: The category of Coq functions `A -> B`.
    + `FunctionFacts`

    + `Monad`: Properties of monads (in the category of functions).
    + `MonadState`: The state monad transformer.
    + `MonadProp`: The nondeterminism monad.

- `Core`: Main definitions for interaction trees.

    + `ITreeDefinition`: Interaction trees, type declaration and primitives.
    + `KTree`: Continuation trees `A -> itree E B`, the first Kleisli category
      of `itree`.
    + `KTreeFacts`
    + `Subevent`: Combinators for extensible effects, injecting events into
      sums.
    + `ITreeMonad`: Instantiation of the `Basics.Monad` interface with
      `itree`.

- `Eq`: Equational theory of interaction trees.

    + `Shallow`: One-step unfolding of cofixpoints.
    + `Eqit`: Strong bisimulation.
    + `UpToTaus`: Weak bisimulation.
    + `SimUpToTaus`: Weak simulation.
    + `EqAxiom`: Axiom that strong bisimulation is propositional equality.
      The library exports that axiom but does not itself make use of it.

- `Indexed`: Indexed types `Type -> Type`.

    + `Sum`: Sum of indexed types.
    + `Function`: The category of parametric functions between indexed types,
      i.e., event morphisms `E ~> F`.
    + `FunctionFacts`
    + `Relation`: Relations on indexed types, i.e.,
      `forall T, E T -> E T -> Prop`.

- `Interp`: Interaction tree transformations.

    + `Interp`: Interpret itrees (`translate`, `interp`).
    + `TranslateFacts`, `InterpFacts`
    + `Handlers`: Event handlers `E ~> itree F`, the second Kleisli category
      of `itree`.
    + `HandlerFacts`
    + `Recursion`: Recursion combinators (`mrec`, `rec`).
    + `RecursionFacts`
    + `Traces`: Interpretation of itrees as sets of traces.

- `Events`: Common event types (see [`theories/Events.v`](./theories/Events.v) for a summary).
