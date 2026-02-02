using Microsoft.AspNetCore.Mvc;
using Npgsql;
using SreDemo.Api.Services;

namespace SreDemo.Api.Controllers;

[ApiController]
[Route("api")]
public class DemoController : ControllerBase
{
    private readonly ILogger<DemoController> _logger;
    private readonly IConfiguration _configuration;
    private readonly DemoService _demoService;

    public DemoController(
        ILogger<DemoController> logger,
        IConfiguration configuration,
        DemoService demoService)
    {
        _logger = logger;
        _configuration = configuration;
        _demoService = demoService;
    }

    /// <summary>
    /// Get current system metrics
    /// </summary>
    [HttpGet("metrics")]
    public ActionResult<DemoMetrics> GetMetrics()
    {
        return Ok(_demoService.GetMetrics());
    }

    /// <summary>
    /// Get sample products (normal operation)
    /// </summary>
    [HttpGet("products")]
    public ActionResult<IEnumerable<Product>> GetProducts()
    {
        _logger.LogInformation("Fetching products");

        var products = Enumerable.Range(1, 10).Select(i => new Product
        {
            Id = i,
            Name = $"Product {i}",
            Price = 9.99m * i,
            Category = i % 2 == 0 ? "Electronics" : "Accessories"
        });

        return Ok(products);
    }

    /// <summary>
    /// Trigger CPU spike for reactive demo
    /// </summary>
    /// <param name="durationSeconds">How long to spike CPU (default: 30)</param>
    /// <param name="intensity">CPU intensity 1-100 (default: 80)</param>
    [HttpPost("heavy-compute")]
    public async Task<ActionResult<CpuResult>> TriggerCpuSpike(
        [FromQuery] int durationSeconds = 30,
        [FromQuery] int intensity = 80)
    {
        _logger.LogWarning("CPU spike triggered via API: Duration={Duration}s, Intensity={Intensity}%",
            durationSeconds, intensity);

        if (durationSeconds > 300)
            return BadRequest("Duration cannot exceed 300 seconds");

        if (intensity < 1 || intensity > 100)
            return BadRequest("Intensity must be between 1 and 100");

        var result = await _demoService.SimulateHighCpuAsync(durationSeconds, intensity);

        return Ok(result);
    }

    /// <summary>
    /// Trigger memory leak for reactive demo
    /// </summary>
    /// <param name="allocationMb">MB to allocate per iteration (default: 50)</param>
    /// <param name="iterations">Number of allocations (default: 10)</param>
    [HttpPost("memory-leak")]
    public ActionResult<MemoryResult> TriggerMemoryLeak(
        [FromQuery] int allocationMb = 50,
        [FromQuery] int iterations = 10)
    {
        _logger.LogWarning("Memory leak triggered via API: AllocationMB={AllocationMB}, Iterations={Iterations}",
            allocationMb, iterations);

        if (allocationMb > 500)
            return BadRequest("Allocation cannot exceed 500 MB per iteration");

        if (iterations > 50)
            return BadRequest("Iterations cannot exceed 50");

        var result = _demoService.SimulateMemoryLeak(allocationMb, iterations);

        return Ok(result);
    }

    /// <summary>
    /// Clear memory leaks
    /// </summary>
    [HttpDelete("memory-leak")]
    public ActionResult<MemoryClearResult> ClearMemoryLeaks()
    {
        _logger.LogInformation("Clearing memory leaks via API");
        var result = _demoService.ClearMemoryLeaks();
        return Ok(result);
    }

    /// <summary>
    /// Trigger slow database query for reactive demo
    /// </summary>
    /// <param name="delaySeconds">Artificial delay in seconds (default: 10)</param>
    [HttpPost("slow-query")]
    public async Task<ActionResult<SlowQueryResult>> TriggerSlowQuery([FromQuery] int delaySeconds = 10)
    {
        _logger.LogWarning("Slow query triggered via API: Delay={Delay}s", delaySeconds);

        if (delaySeconds > 60)
            return BadRequest("Delay cannot exceed 60 seconds");

        var connectionString = _configuration.GetConnectionString("PostgreSqlConnection")
            ?? _configuration["POSTGRESQL_CONNECTION_STRING"];

        var startTime = DateTime.UtcNow;

        if (!string.IsNullOrEmpty(connectionString))
        {
            try
            {
                await using var connection = new NpgsqlConnection(connectionString);
                await connection.OpenAsync();

                // Execute a deliberately slow query using pg_sleep
                var query = $"SELECT pg_sleep({delaySeconds}), 1 as Result;";
                await using var command = new NpgsqlCommand(query, connection);
                command.CommandTimeout = delaySeconds + 10;

                await command.ExecuteScalarAsync();

                _logger.LogWarning("Slow query completed after {Delay}s", delaySeconds);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Slow query failed");
                return StatusCode(500, new { error = ex.Message });
            }
        }
        else
        {
            // Simulate delay without DB
            await Task.Delay(TimeSpan.FromSeconds(delaySeconds));
            _logger.LogWarning("Simulated slow query (no DB connection) completed after {Delay}s", delaySeconds);
        }

        return Ok(new SlowQueryResult
        {
            StartTime = startTime,
            EndTime = DateTime.UtcNow,
            DelaySeconds = delaySeconds,
            UsedDatabase = !string.IsNullOrEmpty(connectionString)
        });
    }

    /// <summary>
    /// Trigger error burst for reactive demo
    /// </summary>
    /// <param name="count">Number of errors to generate (default: 50)</param>
    /// <param name="errorType">Type of error: null, timeout, invalid, argument, generic (default: generic)</param>
    /// <param name="returnError">Whether to return 500 status (default: true)</param>
    [HttpPost("error-burst")]
    public ActionResult<ErrorBurstResult> TriggerErrorBurst(
        [FromQuery] int count = 50,
        [FromQuery] string errorType = "generic",
        [FromQuery] bool returnError = true)
    {
        _logger.LogWarning("Error burst triggered via API: Count={Count}, Type={ErrorType}", count, errorType);

        if (count > 1000)
            return BadRequest("Count cannot exceed 1000");

        _demoService.GenerateErrors(count, errorType);

        var result = new ErrorBurstResult
        {
            ErrorsGenerated = count,
            ErrorType = errorType,
            Timestamp = DateTime.UtcNow
        };

        if (returnError)
        {
            // Return 500 to trigger HTTP 5xx alerts
            return StatusCode(500, result);
        }

        return Ok(result);
    }

    /// <summary>
    /// Trigger mixed chaos for comprehensive demo
    /// </summary>
    [HttpPost("chaos")]
    public async Task<ActionResult<ChaosResult>> TriggerChaos(
        [FromQuery] bool cpu = true,
        [FromQuery] bool memory = true,
        [FromQuery] bool errors = true,
        [FromQuery] bool slowQuery = false)
    {
        _logger.LogWarning("Chaos triggered via API: CPU={CPU}, Memory={Memory}, Errors={Errors}, SlowQuery={SlowQuery}",
            cpu, memory, errors, slowQuery);

        var result = new ChaosResult { Timestamp = DateTime.UtcNow };

        var tasks = new List<Task>();

        if (cpu)
        {
            tasks.Add(Task.Run(async () =>
            {
                result.CpuResult = await _demoService.SimulateHighCpuAsync(15, 70);
            }));
        }

        if (memory)
        {
            result.MemoryResult = _demoService.SimulateMemoryLeak(30, 5);
        }

        if (errors)
        {
            _demoService.GenerateErrors(25, "generic");
            result.ErrorsGenerated = 25;
        }

        if (slowQuery)
        {
            tasks.Add(TriggerSlowQuery(5).ContinueWith(t =>
            {
                if (t.Result.Value is SlowQueryResult sqr)
                    result.SlowQueryResult = sqr;
            }));
        }

        await Task.WhenAll(tasks);

        return Ok(result);
    }
}

public record Product
{
    public int Id { get; init; }
    public string Name { get; init; } = "";
    public decimal Price { get; init; }
    public string Category { get; init; } = "";
}

public record SlowQueryResult
{
    public DateTime StartTime { get; init; }
    public DateTime EndTime { get; init; }
    public int DelaySeconds { get; init; }
    public bool UsedDatabase { get; init; }
}

public record ErrorBurstResult
{
    public int ErrorsGenerated { get; init; }
    public string ErrorType { get; init; } = "";
    public DateTime Timestamp { get; init; }
}

public record ChaosResult
{
    public DateTime Timestamp { get; init; }
    public CpuResult? CpuResult { get; set; }
    public MemoryResult? MemoryResult { get; set; }
    public int ErrorsGenerated { get; set; }
    public SlowQueryResult? SlowQueryResult { get; set; }
}
