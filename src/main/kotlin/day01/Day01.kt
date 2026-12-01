package day01

import util.*

private const val DAY = 1

//private val EXAMPLE = listOf(1,2,2,3,3,4,4,5).map { it.toString() }

fun part1(input: List<String>) =
    input
        .groupBy { it }
        .asSequence()
        .map { it.key to it.value.count() }
        // order by counts
        .sortedByDescending { it.second }
        .take(3)
        .map { it.first.toInt() }
        .reduce { acc, i -> if(acc == 0) i else acc * i  }

fun part2(input: List<String>)=
    input
        .groupBy { it }
        .asSequence()
        .map { it.key to it.value.count() }
        // order by counts
        .sortedBy { it.second }
        .take(3)
        .map { it.first.toInt() }
        .reduce { acc, i -> if(acc == 0) i else acc * i  }

fun main() {
//    val example = example(EXAMPLE)
    val input = readInput(DAY)

//    verify("Part 1 example", part1(example), expected = null)
    solve("Part 1") { part1(input) }

//    verify("Part 2 example", part2(example), expected = null)
    solve("Part 2") { part2(input) }
}
