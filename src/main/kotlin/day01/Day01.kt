package day01

import util.*

private const val DAY = 1

private const val EXAMPLE = """
"""

fun part1(input: List<String>): Any {
    return 0
}

fun part2(input: List<String>): Any {
    return 0
}

fun main() {
    val example = example(EXAMPLE)
    val input = readInput(DAY)

    verify("Part 1 example", part1(example), expected = null)
    solve("Part 1") { part1(input) }

    verify("Part 2 example", part2(example), expected = null)
    solve("Part 2") { part2(input) }
}
