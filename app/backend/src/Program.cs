using Microsoft.ApplicationInsights.Extensibility;
using Npgsql;
using SreDemo.Api.Services;

var builder = WebApplication.CreateBuilder(args);

// Add services
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new()
    {
        Title = "SRE Agent Demo API",
        Version = "v1",
        Description = "API with endpoints to trigger various incidents for Azure SRE Agent demo"
    });
});

// Application Insights
builder.Services.AddApplicationInsightsTelemetry();
builder.Services.Configure<TelemetryConfiguration>(config =>
{
    config.TelemetryInitializers.Add(new CloudRoleNameInitializer("sre-demo-api"));
});

// Health checks
var pgConnectionString = builder.Configuration.GetConnectionString("PostgreSqlConnection") ??
    builder.Configuration["POSTGRESQL_CONNECTION_STRING"] ?? "";

if (!string.IsNullOrEmpty(pgConnectionString))
{
    builder.Services.AddHealthChecks()
        .AddNpgSql(
            connectionString: pgConnectionString,
            name: "postgresql-database",
            tags: new[] { "db", "postgresql", "ready" });
}
else
{
    builder.Services.AddHealthChecks();
}

// Demo services
builder.Services.AddSingleton<DemoService>();

// CORS for frontend
builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

var app = builder.Build();

// Swagger in all environments for demo
app.UseSwagger();
app.UseSwaggerUI(c =>
{
    c.SwaggerEndpoint("/swagger/v1/swagger.json", "SRE Demo API v1");
    c.RoutePrefix = string.Empty; // Swagger at root
});

app.UseHttpsRedirection();
app.UseCors();
app.UseAuthorization();

// Health check endpoints
app.MapHealthChecks("/api/health");
app.MapHealthChecks("/api/health/ready", new Microsoft.AspNetCore.Diagnostics.HealthChecks.HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("ready")
});
app.MapHealthChecks("/api/health/live", new Microsoft.AspNetCore.Diagnostics.HealthChecks.HealthCheckOptions
{
    Predicate = _ => false // Always returns healthy
});

app.MapControllers();

app.Run();

// Custom telemetry initializer
public class CloudRoleNameInitializer : ITelemetryInitializer
{
    private readonly string _roleName;

    public CloudRoleNameInitializer(string roleName) => _roleName = roleName;

    public void Initialize(Microsoft.ApplicationInsights.Channel.ITelemetry telemetry)
    {
        telemetry.Context.Cloud.RoleName = _roleName;
    }
}
