using System.Collections.Concurrent;

namespace SreDemo.Api.Services;

public class DemoService
{
    private readonly ILogger<DemoService> _logger;
    private readonly ConcurrentDictionary<string, byte[]> _memoryLeakSimulator = new();
    private int _memoryLeakCounter = 0;

    public DemoService(ILogger<DemoService> logger)
    {
        _logger = logger;
    }

    /// <summary>
    /// Simulates CPU-intensive operation
    /// </summary>
    public async Task<CpuResult> SimulateHighCpuAsync(int durationSeconds = 30, int intensity = 80)
    {
        _logger.LogWarning("Starting CPU spike simulation: Duration={Duration}s, Intensity={Intensity}%",
            durationSeconds, intensity);

        var startTime = DateTime.UtcNow;
        var endTime = startTime.AddSeconds(durationSeconds);
        var taskCount = Environment.ProcessorCount;

        var tasks = Enumerable.Range(0, taskCount).Select(_ => Task.Run(() =>
        {
            while (DateTime.UtcNow < endTime)
            {
                // CPU-intensive calculation
                var result = 0.0;
                for (int i = 0; i < 1000000; i++)
                {
                    result += Math.Sqrt(i) * Math.Sin(i);
                }

                // Brief pause based on intensity (lower intensity = more pauses)
                if (intensity < 100)
                {
                    Thread.Sleep((100 - intensity) / 10);
                }
            }
        })).ToArray();

        await Task.WhenAll(tasks);

        var duration = DateTime.UtcNow - startTime;
        _logger.LogWarning("CPU spike simulation completed: Actual duration={Duration}", duration);

        return new CpuResult
        {
            StartTime = startTime,
            EndTime = DateTime.UtcNow,
            DurationSeconds = duration.TotalSeconds,
            CoresUsed = taskCount,
            IntensityPercent = intensity
        };
    }

    /// <summary>
    /// Simulates memory leak by allocating memory that isn't released
    /// </summary>
    public MemoryResult SimulateMemoryLeak(int allocationMb = 50, int iterations = 10)
    {
        _logger.LogWarning("Starting memory leak simulation: AllocationMB={AllocationMB}, Iterations={Iterations}",
            allocationMb, iterations);

        var startMemory = GC.GetTotalMemory(false);
        var allocations = new List<string>();

        for (int i = 0; i < iterations; i++)
        {
            var key = $"leak_{_memoryLeakCounter++}_{Guid.NewGuid()}";
            var data = new byte[allocationMb * 1024 * 1024]; // Allocate MB

            // Fill with random data to ensure it's actually allocated
            new Random().NextBytes(data);

            _memoryLeakSimulator.TryAdd(key, data);
            allocations.Add(key);

            _logger.LogWarning("Memory leak iteration {Iteration}: Allocated {MB}MB, Key={Key}",
                i + 1, allocationMb, key);
        }

        var endMemory = GC.GetTotalMemory(false);
        var totalLeaked = _memoryLeakSimulator.Count * allocationMb;

        return new MemoryResult
        {
            MemoryBeforeMb = startMemory / (1024 * 1024),
            MemoryAfterMb = endMemory / (1024 * 1024),
            AllocatedMb = allocationMb * iterations,
            TotalLeakedMb = totalLeaked,
            LeakCount = _memoryLeakSimulator.Count,
            Allocations = allocations
        };
    }

    /// <summary>
    /// Clears simulated memory leaks
    /// </summary>
    public MemoryClearResult ClearMemoryLeaks()
    {
        var count = _memoryLeakSimulator.Count;
        _memoryLeakSimulator.Clear();
        GC.Collect();
        GC.WaitForPendingFinalizers();

        _logger.LogInformation("Cleared {Count} memory leak allocations", count);

        return new MemoryClearResult
        {
            ClearedCount = count,
            CurrentMemoryMb = GC.GetTotalMemory(true) / (1024 * 1024)
        };
    }

    /// <summary>
    /// Generates multiple errors for error rate demo
    /// </summary>
    public void GenerateErrors(int count, string errorType)
    {
        _logger.LogWarning("Generating {Count} errors of type {ErrorType}", count, errorType);

        for (int i = 0; i < count; i++)
        {
            try
            {
                throw errorType switch
                {
                    "null" => new NullReferenceException($"Simulated null reference error #{i + 1}"),
                    "timeout" => new TimeoutException($"Simulated timeout error #{i + 1}"),
                    "invalid" => new InvalidOperationException($"Simulated invalid operation #{i + 1}"),
                    "argument" => new ArgumentException($"Simulated argument error #{i + 1}"),
                    _ => new Exception($"Simulated generic error #{i + 1}")
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Demo error generated: {ErrorNumber}/{TotalErrors}", i + 1, count);
            }
        }
    }

    public DemoMetrics GetMetrics()
    {
        var process = System.Diagnostics.Process.GetCurrentProcess();

        return new DemoMetrics
        {
            CurrentMemoryMb = GC.GetTotalMemory(false) / (1024 * 1024),
            LeakedAllocations = _memoryLeakSimulator.Count,
            ProcessMemoryMb = process.WorkingSet64 / (1024 * 1024),
            ThreadCount = process.Threads.Count,
            Uptime = DateTime.UtcNow - process.StartTime.ToUniversalTime()
        };
    }
}

public record CpuResult
{
    public DateTime StartTime { get; init; }
    public DateTime EndTime { get; init; }
    public double DurationSeconds { get; init; }
    public int CoresUsed { get; init; }
    public int IntensityPercent { get; init; }
}

public record MemoryResult
{
    public long MemoryBeforeMb { get; init; }
    public long MemoryAfterMb { get; init; }
    public int AllocatedMb { get; init; }
    public int TotalLeakedMb { get; init; }
    public int LeakCount { get; init; }
    public List<string> Allocations { get; init; } = new();
}

public record MemoryClearResult
{
    public int ClearedCount { get; init; }
    public long CurrentMemoryMb { get; init; }
}

public record DemoMetrics
{
    public long CurrentMemoryMb { get; init; }
    public int LeakedAllocations { get; init; }
    public long ProcessMemoryMb { get; init; }
    public int ThreadCount { get; init; }
    public TimeSpan Uptime { get; init; }
}
