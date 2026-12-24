# Developer-Steps.md

## Overview

A large collection of zsh shell scripts have be created/collected that should be used in development work.

This is an attempt to get then in a 'working flow'

## Roughly the order

_NOTE_ the 3P means package, plugin, or program

### ./mason_package :package: --using=template_dart --dir=package

The :package: is the name of the package, and the --dir should be **package** or **programs** or **plugins**

This creates a new package, program, or plugin that should be builds.

### pubspec_updater :folder:/:package:

This adds the 3P to the pubspec.yaml file at the root of the repo, and does a 'melos clean && melos bootstrap
to make sure the new package is in scope and can see all the others.

### ./melos_tool/melos_header_fix

Scans all the fancy code created and makes sure the headers in \*.dart files, analysis_options.yaml, README.md,
and CHANGELOG.md has relative paths as the top lines. It visual-sugar to track what file I'm in.

```txt
% ./melos_tool/melos_header_fix         # lists files that need fixin'
% ./melos_tool/melos_header_fix --write # actually update/fixes/writes the headers
```

### ./melos_tool/melos_audit --local --dependencies

This one is for a series of audits to make sure the is clean naming, and no collision within the repo

### ./melos_tool/coverage_run run

This is the ulgy mother-fucker of them all. It will generate the cover-report that gives the fuck-ugly list of
code coverage an percentages. The goal, is to try to have 100% lcov, thought 96% will get a green bar

## The steps

- ./mason_make new_package_name --using=template_dart --dir=package
- pubspec_updater package/new_package_name
- create \*.usecase.dart, add it to the /widgetbook_workspace/lib/package/\*.usecase.dart
- add package name to /widgetbook_workspace/pubspec.yaml
- rinse.. repeat
- ./melos_tool/coverage_run run

## Misc

- dir ... VMS style directory command... gawd I miss the vaxes
- flutter_build_report ... crazy wild reporter/deleter of build files
- git_me --message="commit message" ... does the git command to push the current branch
- grepper ..... kind of like grep
- test_coverage --clear-coverage. ... clears out all the /coverage folders
- words .... fuzzy word search on files in/below the directory it's run from

## Deprecated

- coverage_removal report ... report how much space is being used
- coverage_removal remove ... ❗️ removes the /coverage folders
