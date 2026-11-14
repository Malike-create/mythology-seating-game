class_name ArrangementEnumerator
extends RefCounted

## Iterates every distinct seating of `count` creatures (indices 0..count-1).
## Symmetry (spec section 6.3): a linear table keeps one of each mirror pair;
## a circular table (wrap_around, 3+ seats) keeps one of each rotation and
## mirror class. Usage: reset(); while next(): use `current`.

## Largest table searched exhaustively (10! = 3 628 800 raw).
const MAX_SEATS: int = 10

## Seat -> creature index of the arrangement last returned by next().
var current: PackedInt32Array = PackedInt32Array()

var _count: int = 0
var _circular: bool = false
var _start: int = 0
var _started: bool = false


func reset(count: int, wrap_around: bool) -> void:
	_count = count
	_circular = wrap_around and count > 2
	_start = 1 if _circular else 0
	_started = false
	current = PackedInt32Array()
	current.resize(count)
	for index: int in count:
		current[index] = index


## Advances to the next distinct arrangement; false when exhausted.
func next() -> bool:
	while _advance():
		if _is_canonical():
			return true
	return false


## All arrangements: count!.
static func raw_count(count: int) -> int:
	var total: int = 1
	for factor: int in range(2, count + 1):
		total *= factor
	return total


## Distinct arrangements after symmetry.
static func unique_count(count: int, wrap_around: bool) -> int:
	if wrap_around and count > 2:
		return raw_count(count - 1) / 2
	return raw_count(count) / 2 if count > 1 else 1


## How many raw arrangements each distinct one stands for.
static func symmetry_factor(count: int, wrap_around: bool) -> int:
	return raw_count(count) / unique_count(count, wrap_around)


func _advance() -> bool:
	if not _started:
		_started = true
		return true
	# Next lexicographic permutation of current[_start .. count-1].
	var pivot: int = _count - 2
	while pivot >= _start and current[pivot] >= current[pivot + 1]:
		pivot -= 1
	if pivot < _start:
		return false
	var swap_with: int = _count - 1
	while current[swap_with] <= current[pivot]:
		swap_with -= 1
	var held: int = current[pivot]
	current[pivot] = current[swap_with]
	current[swap_with] = held
	var low: int = pivot + 1
	var high: int = _count - 1
	while low < high:
		held = current[low]
		current[low] = current[high]
		current[high] = held
		low += 1
		high -= 1
	return true


## Keeps the mirror variant with the smaller first/last index (circular:
## seat 1 / last seat; seat 0 is pinned to creature 0, which removes rotations).
func _is_canonical() -> bool:
	if _count < 2:
		return true
	if _circular:
		return current[1] < current[_count - 1]
	return current[0] < current[_count - 1]
