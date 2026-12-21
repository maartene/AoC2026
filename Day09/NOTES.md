# AoC Day 09 - 📝 Notes from the journey 🍅 by 🍅

## 🏷️ Labels

- ✅ done
- 🚧 WIP
- ❌ ERROR
- ⚠️ TODO

## Part 2
The amount of empty spaces is actually pretty small: many are constrained spaces. So maybe  a BFS is enough?
The BFS should end when the path.count == matrix.width \* matrix.height

This took way too much time:
- trying different search approaches before settling on DFS
- trying out path segments that can be merged - dead end
- building up an edge model (not storing the characters/circuits) but only edges that are either on, off or unknown. This helped make reason about the board easier. The part 1 implementation re-implemented using it is a lot simpler than the previous one
- getting rid of allocating (temporary) data structures like dictionaries (this was a 10x speed improvement, good to remember)
- finally had to settle on having Claude help me TDD a Union-Find data structure (never used that one before), but it sounds like a keeper
- union-find made it possible to very quickly check at edge-setting time if a contradiction or small loop occurred, very quickly eliminating possibilities and limiting the search space.