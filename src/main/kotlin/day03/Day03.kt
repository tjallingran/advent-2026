package day03

import util.*

private const val DAY = 3

data class Coordinate(val rowNum: Int, val colNum: Int)

data class Grid(val rows: List<Row>) {
    fun find(rowNum: Int, colNum: Int): Cell? = rows.getOrNull(rowNum)?.cells?.getOrNull(colNum)
}

data class Row(val rowNum: Int, val cells: List<Cell>) {
    fun allTrees() = cells.filter { it.isTree }
    fun nextTrees(startColNum: Int): List<Cell> = cells.drop(startColNum + 1).filter { it.isTree }
}

data class Cell(val rowNum: Int, val colNum: Int, val isTree: Boolean)

/**
 * Approach brainstorm. Easiest solution, not the optimal one.
 *
 * * Go ro by row: start on row 1, find the first tree, consider that the leftmost corner of a possible square (L).
 * * Note that as the current [cursor position for leftmost corners]
 * * Find the next tree on row 1, consider that the rightmost corder of a possible square (R)
 *   (If there is no next tree, there is no square possible, so we've completed the row.)
 * * The distance between L and R, d = R-L, is the size of the edges of the square.
 *   See if there are trees at location d below R AND d below R. If so: count it as a square.
 * * Move to the next tree on row 1, repeat. Once we've completed a row, go to the next row.
 *
 * So, things we need to keep track of:
 * * Cursor position (always leftmost corner only)
 * * Number of squares
 * * While at a cursor position: R (cursor), L, d.
 */
fun part1(input: List<String>): Int {

    val grid = input.toGrid()

    val count = grid.rows.sumOf { row ->
        row.allTrees().sumOf { topLeft: Cell ->
            val topRightsOfPotentialSquare: List<Cell> = row.nextTrees(startColNum = topLeft.colNum)

            val numberOfActualSquaresForCell = topRightsOfPotentialSquare.count { topRight: Cell ->
                isTopEdgeOfASquare(topLeft = topLeft, topRight = topRight, grid = grid)
            }
            numberOfActualSquaresForCell
        }
    }

    return count;
}

fun part2(input: List<String>): Int {


    val grid = input.toGrid()

    val numberOfRotatedSquares = grid.rows.sumOf { row ->
        row.allTrees().sumOf { topLeft: Cell ->
            val topRightsOfPotentialRotatedSquares = topRightCandidates(topLeft = topLeft, grid = grid)
            val numberOfActualRotatedSquaresForCell = topRightsOfPotentialRotatedSquares.count { topRight ->
                isTopEdgeOfARotatedSquare(topLeft = topLeft, topRight = topRight, grid = grid)
            }
            numberOfActualRotatedSquaresForCell
        }
    }
    val numberOfStraightSquares = part1(input)
    return numberOfRotatedSquares + numberOfStraightSquares
}

fun List<String>.toGrid() = this.mapIndexed { rowNum, rowData ->
    Row(
        rowNum = rowNum, cells = rowData.mapIndexed { colNum, cellData ->
            Cell(rowNum = rowNum, colNum = colNum, isTree = cellData == '#')
        })
}.let { Grid(rows = it) }

fun isTopEdgeOfASquare(topLeft: Cell, topRight: Cell, grid: Grid): Boolean {
    val d = topRight.colNum - topLeft.colNum

    val bottomRow = grid.rows.getOrNull(topLeft.rowNum + d) ?: return false
    return bottomRow.cells[topLeft.colNum].isTree && bottomRow.cells[topRight.colNum].isTree
}

fun topRightCandidates(topLeft: Cell, grid: Grid): List<Cell> {
    // If a topRight candidate is on the same row as a topLeft, the square is not rotated, so we can
    // ignore the whole topLeft row.
    // If a topRight candidate is on the same column as a topLeft, the square is not rotated either (it would be
    // the bottomRight node, not topRight, so we can ignore the whole topLeft column.
    // Seeing as the given cell is the topLeft, everything above and to the left of it can be ignored as well.
    // So we only need to look for trees to the right and below.
    return grid.rows.filter { it.rowNum > topLeft.rowNum }
        .flatMap { row -> row.nextTrees(startColNum = topLeft.colNum) }
}

fun isTopEdgeOfARotatedSquare(topLeft: Cell, topRight: Cell, grid: Grid): Boolean {

    // For rotated squares, we don't go straight across the grid, but we make corners.
    // For example, these asterisks could be the top edge:
    //
    //
    // .#***
    // ....#
    // .....
    // #....
    // ...#.
    //
    // That is, we go sideways, then down to go from topLeft to topRight.
    // For topRight to bottomRight, we'd go down by two, then sideways by minus one, so the movement rotates by 90 degrees
    // For bottomRight to bottomLeft, we'd go sideways by minus two, then up by one (down by minus 1)
    // For bottomLeft to topLeft, we'd go up by two (down by minus 2), then sideways by one.
    //
    // That is, all movements are "rotated" by 90 degrees. So, if we have a topLeft and topRight:

    val dx = topRight.colNum - topLeft.colNum
    val dy = topRight.rowNum - topLeft.rowNum

    // Down by dx, sideways by -dy
    val bottomRight = grid.find(rowNum = topRight.rowNum + dx, colNum = topRight.colNum - dy)
    // Cell does not exist
        ?: return false

    // Sideways by -dx, up by dy
    val bottomLeft = grid.find(rowNum = bottomRight.rowNum - dy, colNum = bottomRight.colNum - dx)
    // Cell does not exist
        ?: return false

    return listOf(topLeft, topRight, bottomRight, bottomLeft)
        .also { if(it.all { it.isTree }) println(it.joinToString(separator = ",", prefix = "[", postfix = "]") { "(${it.rowNum}, ${it.colNum})" }) }
        .all { it.isTree }
}


fun main() {
    val input = readInput(DAY)

    val input2 = """
        ..#.#
        ..#.#
        #...#
        .....
        ..#..
    """.trimIndent().lines()

    val input3 = """
       ..#....
       ....#..
       .#....#
       ...#...
       #....#.
       ..#....
       ....#..
    """.trimIndent().lines()

    solve("Part 1") { part1(input) }

    solve("Part 2") { part2(input) }
}
