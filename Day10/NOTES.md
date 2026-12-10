# AoC Day 10 - 📝 Notes from the journey 🍅 by 🍅

## 🏷️ Labels

- ✅ done
- 🚧 WIP
- ❌ ERROR
- ⚠️ TODO

## 🍅 Pomodoro 1
- ⚠️ Read the description
- ⚠️ Import the input data
- ⚠️ Make the example input pass

Learnings about A\*
- My first implementation of A\* was not right yet. It was basically a BFS that uses a priority queue and inserts based on an estimated cost. But that is not correct
- It used the wrong value for estimated costs, because it looked at the robots initial position, not the entries' once (missed an `entry.)``
- make sure never to overestimate the heuristic, so you can even be a bit convervative
- add to visited as you dequeue, because you might need to visit a state more than once (you can get there from a different place

What's wrong with the A part*

1. The heuristic never changes. estimatedCost uses the starting robotPositions from the enclosing function, not entry.robotPositions. So h is the same number for every entry, and only g decides the order. That's why it explores like BFS.
2. The heuristic overestimates. One instruction moves all robots at once, so summing the distances can count more steps than are left. A* only guarantees the shortest answer if h never overestimates. Taking the max over the robots is safe. Manhattan distance is a tighter bound than Euclidean on a grid. A precomputed maze distance (BFS from each shelter) is tighter still.
3. States are marked visited when pushed. That's fine for BFS. In A*, a state found first with a high g could later be reached more cheaply, and that cheaper path gets ignored. Keep a dictionary of the best g per state, or mark a state closed when you pop it.
4. The comparator is expensive. estimatedCost runs on every heap comparison, and instructions.count on a String takes time proportional to its length. Store g and f in Entry instead. Since you only need the count, keep an Int rather than the full instruction string. Breaking ties in favour of the higher g also helps.
