```@meta
CurrentModule = SmoreExamples
```

# API reference

SmoreExamples.jl exports two functions: one lists the bundled notebooks, the other opens one.

## Module

```@docs
SmoreExamples
```

## Functions

```@docs
list_examples
run_example
```

## Types

!!! tierbrief
    [`list_examples`](@ref) returns these two types. They are not exported;
    write `SmoreExamples.ExampleInfo` and `SmoreExamples.ExampleList` to name
    them.

```@docs
ExampleInfo
ExampleList
```

## Environment variable

| Variable | Value | Effect |
|---|---|---|
| `SMOREEXAMPLES_QUIET` | `"true"` | `using SmoreExamples` does not print the list of notebooks in an interactive session. Set it before loading the package. See [Hide the list printed on load](man/running.md#Hide-the-list-printed-on-load). |
