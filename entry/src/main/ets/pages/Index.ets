import { promptAction } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { SudokuEngine } from '../model/SudokuEngine';
import { CellState, Difficulty, DifficultyOption, DIFFICULTIES, SudokuGameState } from '../model/SudokuTypes';

interface CellBorderWidths {
  left: number;
  right: number;
  top: number;
  bottom: number;
}

interface AreaSizeValue {
  width: number;
  height: number;
}

@Entry
@Component
struct Index {
  @State difficulty: Difficulty = 'medium';
  @State cells: CellState[] = [];
  @State solution: number[] = [];
  @State selectedIndex: number = -1;
  @State noteMode: boolean = false;
  @State mistakes: boolean[] = [];
  @State peers: boolean[] = [];
  @State sameNumbers: boolean[] = [];
  @State complete: boolean = false;
  @State contentWidth: number = 360;
  @State message: string = '选择一个空格开始。';

  aboutToAppear(): void {
    this.newGame();
  }

  private newGame(): void {
    const game: SudokuGameState = SudokuEngine.createGame(this.difficulty);
    this.cells = SudokuEngine.cloneCells(game.cells);
    this.solution = game.solution.slice();
    this.selectedIndex = -1;
    this.noteMode = false;
    this.complete = false;
    this.message = '新局已开始。';
    this.refreshHighlights();
  }

  private selectCell(index: number): void {
    this.selectedIndex = index;
    this.refreshHighlights();
  }

  private setDifficulty(value: Difficulty): void {
    if (this.difficulty === value) {
      return;
    }
    this.difficulty = value;
    this.newGame();
  }

  private inputNumber(value: number): void {
    if (this.selectedIndex < 0) {
      this.message = '先选择一个格子。';
      return;
    }
    const current = this.cells[this.selectedIndex];
    if (current.fixed || this.complete) {
      return;
    }

    const next = SudokuEngine.cloneCells(this.cells);
    if (this.noteMode) {
      next[this.selectedIndex].notes = this.toggleNote(next[this.selectedIndex].notes, value);
    } else {
      next[this.selectedIndex].value = value;
      next[this.selectedIndex].notes = [];
    }
    this.cells = next;
    this.afterMove();
  }

  private clearCell(): void {
    if (this.selectedIndex < 0 || this.complete) {
      return;
    }
    const current = this.cells[this.selectedIndex];
    if (current.fixed) {
      return;
    }
    const next = SudokuEngine.cloneCells(this.cells);
    next[this.selectedIndex].value = 0;
    next[this.selectedIndex].notes = [];
    this.cells = next;
    this.message = '已清除当前格。';
    this.afterMove();
  }

  private revealCell(): void {
    if (this.selectedIndex < 0 || this.complete) {
      return;
    }
    const current = this.cells[this.selectedIndex];
    if (current.fixed) {
      return;
    }
    const next = SudokuEngine.cloneCells(this.cells);
    next[this.selectedIndex].value = this.solution[this.selectedIndex];
    next[this.selectedIndex].notes = [];
    this.cells = next;
    this.message = '已填入一个提示。';
    this.afterMove();
  }

  private afterMove(): void {
    this.refreshHighlights();
    if (SudokuEngine.isCompleted(this.cells, this.solution)) {
      this.complete = true;
      this.message = '完成！这一局解开了。';
      promptAction.showToast({ message: '恭喜完成数独' });
      return;
    }
    let wrong = 0;
    for (let i = 0; i < this.mistakes.length; i++) {
      if (this.mistakes[i]) {
        wrong++;
      }
    }
    this.message = wrong > 0 ? `有 ${wrong} 个格子需要再看一眼。` : `进度 ${SudokuEngine.progress(this.cells)}%`;
  }

  private refreshHighlights(): void {
    this.mistakes = SudokuEngine.mistakeIndexes(this.cells, this.solution);
    this.peers = SudokuEngine.peerIndexes(this.selectedIndex);
    this.sameNumbers = SudokuEngine.sameValueIndexes(this.cells, this.selectedIndex);
  }

  private toggleNote(notes: number[], value: number): number[] {
    const next = notes.slice();
    const index = next.indexOf(value);
    if (index >= 0) {
      next.splice(index, 1);
    } else {
      next.push(value);
      next.sort();
    }
    return next;
  }

  private cellText(cell: CellState): string {
    return cell.value === 0 ? '' : `${cell.value}`;
  }

  private cellBackground(index: number): string {
    if (this.mistakes[index]) {
      return AppTheme.ERROR_SOFT;
    }
    if (index === this.selectedIndex) {
      return AppTheme.SELECTED;
    }
    if (this.sameNumbers[index]) {
      return AppTheme.SAME_NUMBER;
    }
    if (this.peers[index]) {
      return AppTheme.SELECTED_SOFT;
    }
    if (this.cells[index].fixed) {
      return AppTheme.FIXED_BG;
    }
    return AppTheme.SURFACE;
  }

  private cellTextColor(index: number): string {
    if (index === this.selectedIndex) {
      return AppTheme.WHITE;
    }
    if (this.mistakes[index]) {
      return AppTheme.ERROR;
    }
    if (this.cells[index].fixed) {
      return AppTheme.TEXT_MAIN;
    }
    return AppTheme.SELECTED;
  }

  private cellBorderWidth(index: number): CellBorderWidths {
    const row = Math.floor(index / 9);
    const col = index % 9;
    return {
      left: col % 3 === 0 ? 2 : 0.5,
      right: col === 8 ? 2 : 0.5,
      top: row % 3 === 0 ? 2 : 0.5,
      bottom: row === 8 ? 2 : 0.5
    };
  }

  private updateContentWidth(areaWidth: number): void {
    const availableWidth = Math.max(320, areaWidth - 28);
    this.contentWidth = Math.min(520, availableWidth);
  }

  build() {
    Scroll() {
      Row() {
        Column({ space: 12 }) {
          this.Header()
          this.DifficultyBar()
          this.Board()
          this.NumberPad()
          this.ActionBar()
        }
        .width(this.contentWidth)
        .padding({ top: 18, bottom: 18 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .onAreaChange((oldArea: Area, newArea: Area) => {
        const size = newArea as AreaSizeValue;
        this.updateContentWidth(size.width);
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG)
  }

  @Builder
  private Header() {
    Row() {
      Column() {
        Text('数独游戏')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.TEXT_MAIN)
        Text(this.message)
          .fontSize(14)
          .fontColor(this.complete ? AppTheme.SELECTED : AppTheme.TEXT_MUTED)
          .maxLines(1)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Button('新局')
        .height(40)
        .width(78)
        .fontSize(15)
        .fontColor(AppTheme.WHITE)
        .backgroundColor(AppTheme.SELECTED)
        .onClick(() => this.newGame())
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private DifficultyBar() {
    Row({ space: 7 }) {
      ForEach(DIFFICULTIES, (item: DifficultyOption) => {
        Button(item.label)
          .height(36)
          .layoutWeight(1)
          .fontSize(13)
          .fontColor(this.difficulty === item.value ? AppTheme.WHITE : AppTheme.TEXT_MAIN)
          .backgroundColor(this.difficulty === item.value ? AppTheme.STRONG_LINE : AppTheme.SURFACE)
          .border({ width: 1, color: AppTheme.LINE })
          .onClick(() => this.setDifficulty(item.value))
      }, (item: DifficultyOption) => item.value)
    }
    .width('100%')
  }

  @Builder
  private Board() {
    Grid() {
      ForEach(this.cells, (cell: CellState, index: number) => {
        GridItem() {
          Stack() {
            if (cell.value === 0 && cell.notes.length > 0) {
              this.Notes(cell.notes)
            } else {
              Text(this.cellText(cell))
                .fontSize(24)
                .fontWeight(cell.fixed ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.cellTextColor(index))
            }
          }
          .width('100%')
          .height('100%')
          .backgroundColor(this.cellBackground(index))
          .border({ width: this.cellBorderWidth(index), color: AppTheme.STRONG_LINE })
          .onClick(() => this.selectCell(index))
        }
      }, (cell: CellState, index: number) => `${index}-${cell.value}-${cell.notes.join('')}`)
    }
    .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
    .rowsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
    .width('100%')
    .aspectRatio(1)
    .backgroundColor(AppTheme.STRONG_LINE)
  }

  @Builder
  private Notes(notes: number[]) {
    Grid() {
      ForEach([1, 2, 3, 4, 5, 6, 7, 8, 9], (value: number) => {
        GridItem() {
          Text(notes.indexOf(value) >= 0 ? `${value}` : '')
            .fontSize(9)
            .fontColor(AppTheme.NOTE)
            .textAlign(TextAlign.Center)
            .width('100%')
        }
      }, (value: number) => `${value}`)
    }
    .columnsTemplate('1fr 1fr 1fr')
    .rowsTemplate('1fr 1fr 1fr')
    .width('86%')
    .height('86%')
  }

  @Builder
  private NumberPad() {
    Grid() {
      ForEach([1, 2, 3, 4, 5, 6, 7, 8, 9], (value: number) => {
        GridItem() {
          Text(`${value}`)
            .width('100%')
            .height('100%')
            .textAlign(TextAlign.Center)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.TEXT_MAIN)
            .backgroundColor(AppTheme.SURFACE)
            .border({ width: 1, color: AppTheme.LINE })
            .onClick(() => this.inputNumber(value))
        }
      }, (value: number) => `${value}`)
    }
    .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
    .rowsTemplate('1fr')
    .columnsGap(4)
    .width('100%')
    .height(46)
  }

  @Builder
  private ActionBar() {
    Row({ space: 8 }) {
      Button(this.noteMode ? '候选开' : '候选关')
        .height(42)
        .layoutWeight(1)
        .fontSize(14)
        .fontColor(this.noteMode ? AppTheme.WHITE : AppTheme.TEXT_MAIN)
        .backgroundColor(this.noteMode ? AppTheme.SELECTED : AppTheme.SURFACE)
        .border({ width: 1, color: AppTheme.LINE })
        .onClick(() => this.noteMode = !this.noteMode)
      Button('清除')
        .height(42)
        .layoutWeight(1)
        .fontSize(14)
        .fontColor(AppTheme.TEXT_MAIN)
        .backgroundColor(AppTheme.SURFACE)
        .border({ width: 1, color: AppTheme.LINE })
        .onClick(() => this.clearCell())
      Button('提示')
        .height(42)
        .layoutWeight(1)
        .fontSize(14)
        .fontColor(AppTheme.WHITE)
        .backgroundColor(AppTheme.NOTE)
        .onClick(() => this.revealCell())
    }
    .width('100%')
  }
}
