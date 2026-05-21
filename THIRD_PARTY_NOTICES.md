# Third Party Notices

## sudoku.js

This project ports the lightweight generation and board-state ideas from the MIT-licensed `robatron/sudoku.js` project into local ArkTS code for HarmonyOS.

- Source: https://github.com/robatron/sudoku.js
- Original author: Rob McGuire-Dale
- License: MIT

The ArkTS implementation in `entry/src/main/ets/model/SudokuEngine.ets` is not a direct drop-in copy. It keeps the same practical model of an 81-cell Sudoku puzzle and local generation/validation, then adapts it to typed HarmonyOS application code.
