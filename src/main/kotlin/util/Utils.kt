package util

import kotlin.io.path.Path
import kotlin.io.path.exists
import kotlin.io.path.readText
import kotlin.time.measureTimedValue

/** Lines of `inputs/dayNN.txt` (trailing newline stripped). Fetch it with `./advent.sh fetch N`. */
fun readInput(day: Int): List<String> {
    val path = Path("inputs/day%02d.txt".format(day))
    check(path.exists()) { "Missing $path — run `./advent.sh fetch $day` or paste the puzzle input there." }
    val text = path.readText().trimEnd('\n')
    check(text.isNotBlank()) { "$path is empty — paste the puzzle input into it." }
    return text.lines()
}

/** Turns a pasted example (in a raw string) into lines. */
fun example(text: String): List<String> = text.trimIndent().trim('\n').lines()

/** Prints ✅/❌ for an example check. Pass `expected = null` while you don't know the answer yet. */
fun <T> verify(label: String, actual: T, expected: T?) {
    when (expected) {
        null -> println("ℹ️  $label: $actual (no expected value set)")
        actual -> println("✅ $label: $actual")
        else -> error("❌ $label: got $actual, expected $expected")
    }
}

/** Runs [block], prints its answer and how long it took. */
fun <T> solve(label: String, block: () -> T): T {
    val (value, time) = measureTimedValue(block)
    println("⭐ $label: $value   ($time)")
    return value
}

// Common AoC helpers — extend as the month goes on.
fun String.ints(): List<Int> = Regex("-?\\d+").findAll(this).map { it.value.toInt() }.toList()
fun String.longs(): List<Long> = Regex("-?\\d+").findAll(this).map { it.value.toLong() }.toList()

/** Splits lines into blocks separated by blank lines. */
fun List<String>.blocks(): List<List<String>> =
    fold(mutableListOf(mutableListOf<String>())) { acc, line ->
        if (line.isBlank()) acc.add(mutableListOf()) else acc.last().add(line)
        acc
    }.filter { it.isNotEmpty() }

data class Point(val x: Int, val y: Int) {
    operator fun plus(o: Point) = Point(x + o.x, y + o.y)
    operator fun minus(o: Point) = Point(x - o.x, y - o.y)
    operator fun times(n: Int) = Point(x * n, y * n)
    val neighbours4 get() = DIRS4.map { this + it }
    val neighbours8 get() = DIRS8.map { this + it }

    companion object {
        val UP = Point(0, -1); val DOWN = Point(0, 1); val LEFT = Point(-1, 0); val RIGHT = Point(1, 0)
        val DIRS4 = listOf(UP, RIGHT, DOWN, LEFT)
        val DIRS8 = (-1..1).flatMap { dy -> (-1..1).map { dx -> Point(dx, dy) } } - Point(0, 0)
    }
}

/** Grid of chars from input lines; `grid[p]` returns null when out of bounds. */
class Grid(val rows: List<String>) {
    val height = rows.size
    val width = rows.firstOrNull()?.length ?: 0
    operator fun get(p: Point): Char? = rows.getOrNull(p.y)?.getOrNull(p.x)
    operator fun contains(p: Point) = p.y in 0..<height && p.x in 0..<width
    val points get() = (0..<height).asSequence().flatMap { y -> (0..<width).map { x -> Point(x, y) } }
    fun find(c: Char): Point = points.first { this[it] == c }
}
