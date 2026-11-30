// Thread - is an execution path of a program. 
// A thread is the smallest unit of execution within a process. 
// A process can have multiple threads, which share the same resources but execute independently.

Thread tread1 = new Thread(CountDown);
tread1.Start();

// Thread thread2 = (inline Start() is allowed if u don't store instance)
new Thread(CountUp).Start();

Console.WriteLine("Main thread complete!");

static void CountDown()
{
    for (int i = 10; i >= 0; i--)
    {
        Console.WriteLine($"CountDown: {i}");
        Thread.Sleep(1000);
    }
    Console.WriteLine("CountDown complete!");
}

static void CountUp()
{
    for (int i = 0; i <= 10; i++)
    {
        Console.WriteLine($"CountUp: {i}");
        Thread.Sleep(1000);
    }
    Console.WriteLine("CountUp complete!");
}