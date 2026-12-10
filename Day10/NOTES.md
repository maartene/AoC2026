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
- runtime is variable depending on which 'road' is taken when


