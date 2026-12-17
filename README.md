# Recipe & Meal Planner

A Python command-line app for CPS 310. Find recipes by ingredient, assign
them to weekdays and turn the week's meals into one grocery list.

The application currently supports:

- loading recipe data from JSON
- listing all recipes
- searching recipes by name
- searching recipes by ingredient (case-insensitive partial matches)
- filtering recipes by category
- viewing recipe details
- assigning multiple recipes to each day and viewing the weekly meal plan during the current session
- generating a grocery list with ingredient totals from the weekly meal plan
- loading basic configuration from `config.json`


## Setup

Use Python 3.12 or 3.13. Docker uses Python 3.12. Run these commands from
the repository root so the app can find its JSON files. The app uses the
Python standard library. The test suite needs pytest from `requirements.txt`.

```sh
git clone https://github.com/smithK01/CPS310-Recipe-Meal-Planner.git
cd CPS310-Recipe-Meal-Planner
```

Use the commands for your operating system. Create the virtual environment
once. Whenever you open a new terminal, activate it again before running
the app or tests.

### Windows PowerShell

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python app.py
```

### macOS or Linux (Bash or Zsh)

```bash
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install -r requirements.txt
python3 app.py
```

## Try a meal plan

1. Choose `5` and search for `chick`. The sample data includes Chicken Alfredo
   (#1) and Chicken Caesar Wrap (#5). Recipe numbers stay the same across menus.
2. Choose `6`, enter `Monday`, then enter `5`. Repeat for `Tuesday` with recipe `1`.
3. Choose `7` to review the week, then `8` to see the grocery list. The two
   recipes need 0.75 and 1.5 lb of chicken breast, so the list shows `2.25 lb chicken breast`.
4. Choose `9` to exit. The plan is kept in memory and clears on exit.

Options `1` through `4` list recipes, search by name, filter by category and
show details. Ingredient searches accept partial names in any letter case.
Use full weekday names. Each assignment adds a meal, including repeats.
The list combines units such as `cup` and `cups` and keeps different units
like cans and cups separate. It does no unit conversions.

## Run tests

Choose `9` to exit the app. In the same terminal, with the virtual
environment still active, run the tests on any of the systems above.

### Windows PowerShell

```powershell
python -m pytest -v
```

### macOS or Linux (Bash or Zsh)

```bash
python3 -m pytest -v
```

When you finish working, run `deactivate` to leave the virtual environment.

`test_recipe_utils.py` checks the functions in `recipe_utils.py`.
`test_app.py` runs `app.py` as a subprocess with temporary JSON files and
scripted input. The tests leave the sample data alone.

## Run in Docker

With Docker running in Linux container mode, build from the repository root.
The image includes Python and the sample data. No local Python setup is needed.

```sh
docker build -t recipe-planner .
docker run --rm -it recipe-planner
```

The menu reads from standard input. Use `-it` for interactive use or `-i`
for piped input. Try the meal plan above to verify the image. Rebuild after
changing the source or sample data.

## Configuration and automation

- `config.json` sets the menu title and the path to `recipes.json`. Each recipe
  provides its own serving count. The starter's `default_servings` setting is unused.
- Use sample data in tracked JSON files. No login, API keys or environment
  variables are required. The Docker build includes only the two app modules
  and the two sample JSON files. Keep personal data out of all four files.

## Continuous integration

[Planner CI](.github/workflows/ci.yml) runs on pull requests targeting
`main` and on pushes to `main`. Open the
[Actions runs](https://github.com/smithK01/CPS310-Recipe-Meal-Planner/actions)
to see each result.

- Six jobs run the full pytest suite. Ubuntu, Windows and macOS each run
  Python 3.12 and 3.13. Each job installs `requirements.txt` on its own
  runner. A failure in one combination leaves the others running.
- A separate Ubuntu job builds the runtime image and runs the two-meal
  example above. It checks both weekdays, the combined chicken quantity
  and the exit message. The image uses only the Python standard library.
