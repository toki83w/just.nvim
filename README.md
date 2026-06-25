# just.nvim

Neovim plugin to run [just](https://github.com/casey/just) tasks from inside the editor, with fuzzy tab-completion, parameter hints,
and a dedicated [ToggleTerm](https://github.com/toki83w/toggleterm.nvim) terminal.

## Requirements

* [toggleterm.nvim](https://github.com/toki83w/toggleterm.nvim)
* `just` in `$PATH`

## Installation

**lazy.nvim**
```
{
  "toki83w/just.nvim",
  dependencies = { "toki83w/toggleterm.nvim" },
  config = function()
    require("just").setup({ term_id = 1 })
  end,
}
```

## Setup

```
require("just").setup({
  term_id = 1,  -- ToggleTerm terminal id to reuse
})
```

## Usage

```
:J <task> [arg...] [task] [arg...]
```

Accepts the same syntax as `just` on the command line. Multiple tasks and their arguments can be chained.

**Examples**

| Command                    | What runs                    |
|----------------------------|------------------------------|
| `:J build`                 | `just build`                 |
| `:J deploy /tmp/out`       | `just deploy /tmp/out`       |
| `:J build deploy /tmp/out` | `just build deploy /tmp/out` |

## Tab Completion

Press `<Tab>` while typing after `:J` to get fuzzy suggestions.

* **Task names** are suggested at any position where a new task is expected.
* **Parameter placeholders** are suggested when a task's arguments are being filled in.

**Examples** (given `build` and `deploy FOLDER` in the justfile):

| Input              | Suggestions |
|--------------------|-------------|
| `:J bd<Tab>`       | `build`     |
| `:J dp<Tab>`       | `deploy`    |
| `:J build <Tab>`   | all tasks   |
| `:J deploy <Tab>`  | `FOLDER`    |
| `:J build dp<Tab>` | `deploy`    |

Matching is case-insensitive fuzzy subsequence: every character of the query must appear in order in the candidate.

## Parameter Hints

When typing a task's arguments, a floating hint appears above the cursor showing the remaining parameter names. Given `count FROM TO STEP`:

* `:J count` -> hint shows `FROM TO STEP`
* `:J count 1` -> hint shows `TO STEP`
* `:J count 1 10` -> hint shows `STEP`
* `:J count 1 10 2` -> hint disappears

## Justfile Discovery

The justfile is found by searching upward from the current working directory, the same way `just` itself does. Files named `justfile`, `Justfile`, or `.justfile` are recognised.

## Justfile Parameter Parsing

Parameters are parsed from recipe headers of the form:

```
recipe-name param1 param2:
    ...
```

## Tests

```
tests/run_tests.sh
```
