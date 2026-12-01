package day01

import util.*

private const val DAY = 1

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
    val input = readInput(DAY)

    solve("Part 1") { part1(input) }

    solve("Part 2") { part2(input) }
}
