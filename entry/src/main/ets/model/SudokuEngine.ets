import { CellState, Difficulty, DIFFICULTIES, SudokuGameState } from './SudokuTypes';

const BOARD_SIZE: number = 81;
const ROW_SIZE: number = 9;

export class SudokuEngine {
  static createGame(difficulty: Difficulty): SudokuGameState {
    const solution = SudokuEngine.createSolvedBoard();
    const puzzle = SudokuEngine.createPuzzle(solution, SudokuEngine.cluesFor(difficulty));
    const cells = puzzle.map((value: number): CellState => {
      return {
        value,
        fixed: value !== 0,
        notes: []
      };
    });
    return { puzzle, solution, cells };
  }

  static cloneCells(cells: CellState[]): CellState[] {
    return cells.map((cell: CellState): CellState => {
      return {
        value: cell.value,
        fixed: cell.fixed,
        notes: cell.notes.slice()
      };
    });
  }

  static isCompleted(cells: CellState[], solution: number[]): boolean {
    for (let i = 0; i < BOARD_SIZE; i++) {
      if (cells[i].value !== solution[i]) {
        return false;
      }
    }
    return true;
  }

  static mistakeIndexes(cells: CellState[], solution: number[]): boolean[] {
    const result: boolean[] = [];
    for (let i = 0; i < BOARD_SIZE; i++) {
      result.push(cells[i].value !== 0 && cells[i].value !== solution[i]);
    }
    return result;
  }

  static sameValueIndexes(cells: CellState[], selectedIndex: number): boolean[] {
    const result: boolean[] = [];
    const selectedValue = selectedIndex >= 0 ? cells[selectedIndex].value : 0;
    for (let i = 0; i < BOARD_SIZE; i++) {
      result.push(selectedValue !== 0 && cells[i].value === selectedValue);
    }
    return result;
  }

  static peerIndexes(selectedIndex: number): boolean[] {
    const result: boolean[] = [];
    const row = Math.floor(selectedIndex / ROW_SIZE);
    const col = selectedIndex % ROW_SIZE;
    const boxRow = Math.floor(row / 3);
    const boxCol = Math.floor(col / 3);
    for (let i = 0; i < BOARD_SIZE; i++) {
      const currentRow = Math.floor(i / ROW_SIZE);
      const currentCol = i % ROW_SIZE;
      const currentBoxRow = Math.floor(currentRow / 3);
      const currentBoxCol = Math.floor(currentCol / 3);
      result.push(
        selectedIndex >= 0 &&
          (currentRow === row || currentCol === col || (currentBoxRow === boxRow && currentBoxCol === boxCol))
      );
    }
    return result;
  }

  static progress(cells: CellState[]): number {
    let filled = 0;
    for (let i = 0; i < BOARD_SIZE; i++) {
      if (cells[i].value !== 0) {
        filled++;
      }
    }
    return Math.floor(filled * 100 / BOARD_SIZE);
  }

  private static cluesFor(difficulty: Difficulty): number {
    for (let i = 0; i < DIFFICULTIES.length; i++) {
      if (DIFFICULTIES[i].value === difficulty) {
        return DIFFICULTIES[i].clues;
      }
    }
    return 34;
  }

  private static createSolvedBoard(): number[] {
    const board: number[] = new Array<number>(BOARD_SIZE).fill(0);
    SudokuEngine.fillBoard(board, 0);
    return board;
  }

  private static fillBoard(board: number[], index: number): boolean {
    if (index >= BOARD_SIZE) {
      return true;
    }
    if (board[index] !== 0) {
      return SudokuEngine.fillBoard(board, index + 1);
    }

    const numbers = SudokuEngine.shuffle([1, 2, 3, 4, 5, 6, 7, 8, 9]);
    for (let i = 0; i < numbers.length; i++) {
      const value = numbers[i];
      if (SudokuEngine.canPlace(board, index, value)) {
        board[index] = value;
        if (SudokuEngine.fillBoard(board, index + 1)) {
          return true;
        }
        board[index] = 0;
      }
    }
    return false;
  }

  private static createPuzzle(solution: number[], clues: number): number[] {
    const puzzle = solution.slice();
    const indexes = SudokuEngine.shuffle(SudokuEngine.range(BOARD_SIZE));
    const cellsToRemove = Math.max(0, BOARD_SIZE - clues);

    for (let i = 0; i < cellsToRemove && i < indexes.length; i++) {
      puzzle[indexes[i]] = 0;
    }
    return puzzle;
  }

  private static canPlace(board: number[], index: number, value: number): boolean {
    const row = Math.floor(index / ROW_SIZE);
    const col = index % ROW_SIZE;
    for (let i = 0; i < ROW_SIZE; i++) {
      if (board[row * ROW_SIZE + i] === value || board[i * ROW_SIZE + col] === value) {
        return false;
      }
    }

    const boxStartRow = Math.floor(row / 3) * 3;
    const boxStartCol = Math.floor(col / 3) * 3;
    for (let r = 0; r < 3; r++) {
      for (let c = 0; c < 3; c++) {
        if (board[(boxStartRow + r) * ROW_SIZE + boxStartCol + c] === value) {
          return false;
        }
      }
    }
    return true;
  }

  private static range(length: number): number[] {
    const values: number[] = [];
    for (let i = 0; i < length; i++) {
      values.push(i);
    }
    return values;
  }

  private static shuffle(values: number[]): number[] {
    const result = values.slice();
    for (let i = result.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = result[i];
      result[i] = result[j];
      result[j] = temp;
    }
    return result;
  }
}
