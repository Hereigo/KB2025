In .NET, there is no single global queue of tasks.

When you start multiple concurrent operations, the place where they are queued depends on what kind of work is being performed.

1. CPU-bound work (Task.Run)
Task t1 = Task.Run(() => DoWork1());
Task t2 = Task.Run(() => DoWork2());


These tasks are placed into the .NET ThreadPool work queue.

Queue owner: ThreadPool
Storage: internal work-stealing queues inside the .NET runtime
Workers: ThreadPool threads

Simplified:

Task.Run()
    ↓
ThreadPool Queue
    ↓
ThreadPool Thread #1
ThreadPool Thread #2
ThreadPool Thread #3


The CLR manages these queues automatically.

2. Async I/O work (await)
await httpClient.GetAsync(url);


This is different.

No thread sits in a queue waiting for the HTTP response.

Instead:

.NET starts an asynchronous OS operation.
Windows/Linux kernel tracks it.
When I/O completes, the OS notifies .NET.
Continuation is queued back to the ThreadPool.

Simplified:

App
 ↓
HttpClient
 ↓
OS Network Stack
 ↓
Request in OS/kernel
 ↓
Response arrives
 ↓
Continuation queued to ThreadPool


The "queue" is mostly maintained by the operating system, not by .NET.

3. Task.WhenAll
await Task.WhenAll(
    Process1(),
    Process2(),
    Process3());


WhenAll creates no queue.

It:

keeps references to the tasks
tracks completion count
completes when all child tasks finish

Think of it as a coordinator:

Task1 ----\
Task2 ----- > WhenAll
Task3 ----/

4. Custom queues

Sometimes developers create their own queues:

ConcurrentQueue<Job> jobs = new();

jobs.Enqueue(job1);
jobs.Enqueue(job2);


or

Channel<Job>
BlockingCollection<Job>
TPL Dataflow


In this case, the queue is wherever your application stores it.

How can thousands of tasks exist with only a few threads?

Example:

var tasks = Enumerable.Range(0, 10000)
    .Select(_ => httpClient.GetAsync(url));

await Task.WhenAll(tasks);


You may have:

10,000 Task objects in memory
~20-100 ThreadPool threads
thousands of outstanding socket operations managed by the OS

A Task is usually just a state machine and metadata. It does not mean one thread per task.

Where is the queue physically stored?

For ThreadPool work:

inside the .NET runtime process memory
local worker queues (per thread)
global ThreadPool queue

For async I/O:

OS kernel structures (I/O Completion Ports on Windows, epoll/io_uring on Linux)
completion notifications are later pushed into the ThreadPool queue

So the short answer is:

When multiple .NET tasks run concurrently, CPU-bound work is usually queued in the ThreadPool's internal queues, while async I/O work is primarily tracked by the operating system's I/O subsystem. A Task object itself is not necessarily sitting in a queue waiting for a thread.
