local N = 5

type State = 
      "Thinking" --> philosopher is thinking
      | "Hungry" --> philosopher is trying to get forks
      | "Eating" --> phylosopher is eating

-- Return the left neighbor index of the philosopher
local function left(i: number): number
   return (i - 1 + N) % N --> N is added for the case when i - 1 is negative, make the search Ciclicy.
end

-- Return the right neighbor index of the philosopher
local function right(i: number): number
   return (i + 1) % N --> N is added for the case when i + 1 is more than N, make the search Ciclicy.
end

local state = {}:: { State }

local function test(i: number)
   if state[i] == "Hungry" and state[left(i)] ~= "Eating" and state[right(i)] ~= "Eating" then
      state[i] = "Eating"
   end
end

local function think(i: number)
   local duration = math.random(400, 800) / 100
   print(`{i} is thinking duration {duration}s`)
   -- task.wait(duration)
end

local function takeForks(i: number)
   state[i] = "Hungry"
   print(`{i} is hungry`)
   test(i)
end

local function eat(i: number)
   local duration = math.random(400, 800) / 100
   print(`{i} is eating duration {duration}s`)
   -- task.wait(duration)
end

local function putForks(i: number)
   state[i] = "Thinking"
   test(left(i))
   test(right(i))
end

local function philosopher(i: number)
   think(i)
   takeForks(i)
   eat(i)
   putForks(i)
end

local i = 1
while true do
   i = (i + 1) % N + 1
   philosopher(i)
end