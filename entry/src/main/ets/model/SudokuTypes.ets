export type Difficulty = 'easy' | 'medium' | 'hard' | 'expert';

export interface CellState {
  value: number;
  fixed: boolean;
  notes: number[];
}

export interface SudokuGameState {
  puzzle: number[];
  solution: number[];
  cells: CellState[];
}

export interface DifficultyOption {
  label: string;
  value: Difficulty;
  clues: number;
}

export const DIFFICULTIES: DifficultyOption[] = [
  { label: '简单', value: 'easy', clues: 42 },
  { label: '中等', value: 'medium', clues: 34 },
  { label: '困难', value: 'hard', clues: 28 },
  { label: '专家', value: 'expert', clues: 24 }
];
