package day02

import jdk.javadoc.internal.doclets.formats.html.markup.HtmlStyle
import util.*
import kotlin.let

private const val DAY = 2

const val waypointSegment = "roygbv"
val waypoints = waypointSegment.repeat(1000)

fun part1(program: String): Int {

    var distance = 0

    program
        .toList() // Split string into chars
        .forEach { wayPointColour ->
            val indexDelta = waypoints
                .substring(distance)
                .toList() // Split string into chars
                .indexOfFirst { it == wayPointColour }
                .also { it }
                // Cannot stay at the same index twice, so we need to go to the next one.
                // It's a given that the next one is 6 further
                .let { if (it == 0) 6 else it }
            distance += indexDelta
        }

    return distance

}

// We can approach part 2 in two ways:
// - Use the knowledge of the fixed ordering of the waypoints and that we always start at r, to get a fixed optimum
//   sort order: r > v -> b -> g -> y -> o
// - A more general solution where we calculate the distance to the next waypoints and get the maximum one.
//   We don't need the more general solution, so we'll hard-code the sorting
fun part2(program: String): Int {

    val longestDistanceProgram =
        program
            .toList()
            .sortedWith(
                compareByDescending<Char> { it == 'r' }
                    .thenByDescending { it == 'v' }
                    .thenByDescending { it == 'b' }
                    .thenByDescending { it == 'g' }
                    .thenByDescending { it == 'y' }
                    .thenByDescending { it == 'o' }
            ).joinToString(separator = "")


    // Calculate the resulting distance using the algorithm from part 1
    return part1(longestDistanceProgram)
}

// Don't need this, as we can hard-code the ordering, see comments above part2
fun distanceToNext(currentWaypoint: Char, nextWaypoint: Char) =
    waypointSegment
        .repeat(2)
        .toList()
        .dropWhile { it != currentWaypoint }
        .drop(1) // also drop the current waypoint
        .indexOfFirst { it == nextWaypoint }
        .also { if (it == -1) throw RuntimeException("Waypoint $nextWaypoint not found!") }

fun main() {
    val input = readInput(DAY)
        .first() // We know we only have a single line of input

    solve("Part 1") { part1(input) }

    solve("Part 2") { part2(input) }
}
