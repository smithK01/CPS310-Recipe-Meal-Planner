# CPS 310 Final Reflection

## 1. Project Summary

I chose Search by Ingredient, Assign Recipes to Specific Days, and Generate a Grocery List. They fit the way I'd use the planner. If I have chicken, I can enter part of the ingredient name under option 5. Option 6 adds a recipe to any day of the week, and option 7 shows the week in order. I can assign more than one recipe to the same day. Option 8 totals the ingredients for every assignment. The plan lasts until I exit.

## 2. Feature Challenge

The grocery list was the hardest. If I make the same thing twice, both meals have to count. If I make Turkey Taco Bowls and Black Bean Quesadillas, I need one can of black beans and one cup of black beans. Adding those together as “2 black beans” would be useless. In `generate_grocery_list` I group by both ingredient name and unit, treat cup and cups alike, and use `Decimal` so amounts like 0.1 and 0.2 add up to 0.3.

## 3. Git Workflow

I used `fix/recipe-numbering` for [PR #8](https://github.com/smithK01/CPS310-Recipe-Meal-Planner/pull/8). The assignment menu from [PR #5](https://github.com/smithK01/CPS310-Recipe-Meal-Planner/pull/5) used numbers from the full recipe list, but a search started counting again at 1. I wanted to see the new tests fail on the existing code before changing how the menu displayed results. A separate branch let me commit those tests without leaving `main` with a failing suite. Once all 23 tests passed, I merged the fix into `main` in commit `52998f2`.

## 4. Commit Quality

I'd pick `159fc6c`, which added the regression tests. It gives a reviewer a way to reproduce the problem without having to take my word for it. At that commit, 21 tests passed and two failed. The next commit, `47464dd`, changed how the app displayed recipe numbers. The same 23 tests then passed. Keeping the changes separate makes it easy to check that the fix worked without changing what the tests expected.

## 5. Testing Confidence

I get the most confidence from `test_generate_grocery_list_totals_ingredients_by_name_and_unit`. It uses two different meals. The result has to keep the beans in two separate rows and combine salsa and SALSA into exactly 0.3 cup, even though the units are written differently. A function that simply adds everything with the same name would fail that test.

## 6. Testing Curveball

The original 20 tests passed even when the recipe numbers changed between a search and an assignment. One test could find the right recipe and another could assign a valid number, but neither checked whether that number meant the same thing on both screens. I'd ask the user for their exact inputs and data, reproduce the problem, and make a test out of that sequence.

## 7. Regression

Before the fix, searching for chicken showed Chicken Caesar Wrap as #2. On the assignment menu, #2 was Turkey Taco Bowls. The search had started counting again at 1. The new test `test_search_numbers_match_the_recipe_used_for_planning` caught that with a smaller example. Chicken Wrap is the second recipe and the only match, so it has to stay #2. The test failed on the checkpoint code. The fix numbers the full list first and then displays the matches. Both numbering tests passed after that change, and the full local suite passed all 23 cases.

## 8. Docker

My Windows machine runs Python 3.13.3. Installing `requirements.txt` there gives me pytest 8.3.5, but it doesn't set up a particular Python version, put the recipe files in place or tell the app where to start. The `Dockerfile` provides Python 3.12, copies the two Python modules and both JSON files into `/app`, and starts the menu from that directory.

I considered installing `requirements.txt` in the image too. It only lists pytest, and the planner uses Python's standard library for everything from reading JSON to totaling ingredients with `Decimal`. Keeping pytest in the development and CI environments saves installing extra packages in the image. I checked with `python -m pip list` inside the container. Only pip was listed.

I ran `docker run --rm -it recipe-planner` and searched for chicken. The wrap stayed #5 and Alfredo stayed #1. I assigned them to Monday and Tuesday respectively. The grocery list showed 2.25 lb of chicken breast, exactly what I expected from adding 0.75 and 1.5 lb. Option 9 exited cleanly.

## 9. Docker Curveball

First I'd check the working directory and the files in the image. The app opens `config.json` relative to where it starts, and the config points to `recipes.json`. A missing file or a filename with different capitalization could explain a failure on Linux. Second, if the menu prints and immediately quits with an EOF error, I'd check the run command. The menu calls `input()`, so I use `-it` at a terminal and `-i` for scripted input.

## 10. Continuous Integration

[Planner CI](.github/workflows/ci.yml) runs when I open or update a pull request targeting `main` and when I push or merge into `main`. A push to a feature branch before I open a PR doesn't start this workflow.

I set up a test matrix so I could check the same code on Ubuntu, Windows and macOS with Python 3.12 and 3.13. That gives me six jobs. Each runner checks out the code, sets up its version of Python, installs the packages in `requirements.txt` and runs `python -m pytest -v`. I turned off `fail-fast` so if one job fails I can still see which other combinations worked. A failure still counts against the run.

A separate Ubuntu job builds the Docker image and runs the two-meal example from the README. It checks Monday's wrap, Tuesday's Alfredo, the 2.25 lb chicken total and the exit message. GitHub shows the status and logs for each job. All seven jobs passed in the [first run on PR #12](https://github.com/smithK01/CPS310-Recipe-Meal-Planner/actions/runs/50126762226) for commit `cb4371c`. The two notices were about waiting for macOS runners.

## 11. CI Curveball

A green run means the tests passed on all six combinations for that revision and the Linux container passed the menu check. The distinction matters because Docker gives me a consistent environment, while running pytest directly on each operating system can catch differences such as how file paths are handled.

It still wouldn't prove every recipe is correct. The CLI tests use temporary recipes and the container example uses just two meals. A typo in the quantity for a different sample recipe could make it through. The result also belongs to the revision that ran. After a merge, the push to `main` triggers another run for the merged code.

## 12. AI-Assisted Development

I used ChatGPT to help draft code and tests, review PRs, and set up Docker and CI. I also used it to draft and review the README and this reflection.

One suggestion I kept was testing `app.py` by running it with scripted input and temporary JSON files. I checked what the test actually proved. In `test_main_generates_grocery_list_from_assigned_recipes` the app starts with an empty plan, adds oatmeal and prints 0.5 cup of oats. The test also checks that eggs from the unassigned omelet stay off the list. That last check would catch a calculation that used every recipe in the file. I also ran the new numbering tests before applying the suggested fix. Seeing the two failures first showed me the tests could actually detect the problem.

## 13. AI Judgment

I asked whether we could run pytest in Docker. ChatGPT suggested a multi-stage `Dockerfile` with a separate test image. That would let me run the suite in a consistent Linux environment, but I also wanted to know if the app would run directly on someone else's operating system. My own setup uses Windows and Python 3.13, while the image uses Linux and Python 3.12.

I decided against the multi-stage `Dockerfile`. I kept the single runtime image and ran pytest directly on the GitHub runners. This way I can check the planner on three operating systems and still test what a user gets when they run the Docker image.

## 14. Security & Privacy

The repo is public, so I checked whether personal files could end up in a commit or the image. I added `.gitignore` rules for local environment files and private keys. In `.dockerignore` I excluded everything except the four files the app needs. I ran `ls -la /app` inside the container and found only `app.py`, `recipe_utils.py`, `config.json` and `recipes.json`.

The ignore rules can't protect private information typed into those four files. In the version on PR #12, `config.json` contains the menu title, recipe filename and default serving count. The ten recipes in `recipes.json` are sample data. The weekly plan I enter stays in memory and disappears when I exit.

I also checked the user the container runs as. The files belonged to root, but `id` showed UID and GID 10001. The planner could read the files and run the whole menu without root privileges.

## 15. Professional Handoff

The [README](README.md) gives setup, run, test and Docker commands and a two-meal example with a result another developer can check by hand. At Checkpoint 1 I got “`No module named pytest`” because I ran the global Python interpreter. That's why I wanted the README to show exactly how to activate the virtual environment and run pytest on each platform.

`app.py` handles prompts and output. `recipe_utils.py` holds the search, assignment and grocery logic. The two test files follow that same split. Issues #1–#3 and PRs #4–#6 explain the work behind the three features, and the Actions logs show which checks ran on a given change.

## 16. Final Self-Assessment

I'm most proud of how the three features work together. I can find two meals that use chicken, put them on different days and get one total of 2.25 lb for the week. I'd test that whole sequence earlier next time. I had all three features merged before I caught the recipe numbers changing between menus.

With another week I'd start by saving the plan locally. Right now closing the program loses the whole week. I'd save the assignments and regenerate the grocery list when the plan loads so I wouldn't have to keep two saved copies in sync. I'd test reopening the app after a change and keep the personal plan out of Git.

---

# CPS 310 Checkpoint 1 Reflection

## Features

- search by ingredient
- assign recipes to specific days of the week
- create a grocery list

## Why Those Features?

1. Because I felt they would be the easiest to implement
2. Because I felt they were also the most interesting integrations that make the application more useful if I were to ever use it.

## Most difficult feature

The grocery list. A recipe can appear more than once in the same plan, and each assignment has to count toward the total. The list also has to treat cup and cups as the same unit and keep a can of black beans separate from a cup of black beans. I used `Decimal` for quantities so amounts such as 0.1 and 0.2 add up to 0.3.

## Which GitHub Issues Represent My Planned Work

- Search by Ingredient. Issue #1
- Assign Recipes to Specific Days. Issue #2
- Generate a Grocery List. Issue #3

Although, I've gotten through all three at time of writing.

## Which Branch/PR Best Represents My Development Process

The `feature/assign-recipes-to-days` branch. I reused the recipe selection prompt, put the day validation and assignment in `recipe_utils.py`, and tested both the utility and the menu. I linked the PR to Issue #2 and merged it into `main`.

## One Meaningful Commit and Its Changes

Commit `45bb659` added the grocery list, including the menu option and the logic to total ingredients by name and unit. It also updated README.md and added tests for the totals and the menu. Keeping these changes together makes it possible to review the behavior, run its tests, and try it from the menu in the same commit.

## What Tests Were Added

- Ingredient search covers partial matches with mixed capitalization, searching ingredient names, blank searches, and recipes without ingredients.
- Meal planning covers multiple recipes on the same day, weekday order, and invalid days and recipe numbers.
- Grocery lists cover combining matching units, keeping different units separate, counting repeated assignments, and handling an empty plan. The menu test launches the app with temporary JSON files and checks the printed output.

The full suite passed 20 pytest cases, including the seven starter tests, on a clean checkout of `main` at `ad1d981`.

## One Bug or Mistake Caught During Testing

I ran `python -m pytest -v` in PowerShell and got `No module named pytest`. The error path pointed to my global Python installation. The project's `.venv` already had pytest installed, so I reran it with `.\.venv\Scripts\python.exe -m pytest -v`. All 11 ingredient-search branch tests passed on that run.

## One Improvement I Could Make

I think the ability to save the recipes assigned to days, and the grocery list would be nice. I might also want to add the ability to add ingredients and/or meals if I have additional time.

## My Plan For Remaining Work

I plan to add a `Dockerfile` and `.dockerignore`, verify that the image builds and the menu works in a container, and set up GitHub Actions to run pytest on pushes and pull requests. I will update README.md with the container commands and review what Git tracks for local files or sensitive information.
