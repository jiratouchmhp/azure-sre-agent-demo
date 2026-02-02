import React, { useState, useEffect } from 'react';

const API_BASE = window.ENV?.API_BASE_URL || '';

function App() {
  const [metrics, setMetrics] = useState(null);
  const [health, setHealth] = useState('unknown');
  const [loading, setLoading] = useState({});
  const [results, setResults] = useState({});
  const [error, setError] = useState(null);

  // Fetch metrics on load and every 5 seconds
  useEffect(() => {
    const fetchData = async () => {
      try {
        // Fetch health
        const healthRes = await fetch(`${API_BASE}/api/health`);
        setHealth(healthRes.ok ? 'healthy' : 'unhealthy');

        // Fetch metrics
        const metricsRes = await fetch(`${API_BASE}/api/metrics`);
        if (metricsRes.ok) {
          setMetrics(await metricsRes.json());
        }
      } catch (err) {
        setHealth('error');
        console.error('Failed to fetch data:', err);
      }
    };

    fetchData();
    const interval = setInterval(fetchData, 5000);
    return () => clearInterval(interval);
  }, []);

  const triggerScenario = async (endpoint, name, method = 'POST') => {
    setLoading(prev => ({ ...prev, [name]: true }));
    setResults(prev => ({ ...prev, [name]: null }));
    setError(null);

    try {
      const res = await fetch(`${API_BASE}${endpoint}`, { method });
      const data = await res.json();
      setResults(prev => ({
        ...prev,
        [name]: {
          success: res.ok,
          status: res.status,
          data
        }
      }));
    } catch (err) {
      setError(`Failed to trigger ${name}: ${err.message}`);
    } finally {
      setLoading(prev => ({ ...prev, [name]: false }));
    }
  };

  const getHealthClass = () => {
    switch (health) {
      case 'healthy': return 'status-healthy';
      case 'unhealthy': return 'status-error';
      default: return 'status-warning';
    }
  };

  return (
    <div>
      {/* Navigation */}
      <nav className="navbar navbar-dark mb-4">
        <div className="container">
          <span className="navbar-brand mb-0 h1">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="white" className="me-2">
              <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>
            </svg>
            Azure SRE Agent Demo
          </span>
          <span className="navbar-text">
            Status: <strong className={getHealthClass()}>{health.toUpperCase()}</strong>
          </span>
        </div>
      </nav>

      <div className="container">
        {error && (
          <div className="alert alert-danger alert-dismissible fade show" role="alert">
            {error}
            <button type="button" className="btn-close" onClick={() => setError(null)}></button>
          </div>
        )}

        {/* Metrics Cards */}
        <div className="row mb-4">
          <div className="col-md-3">
            <div className="card text-center p-3">
              <div className="metric-value text-primary">
                {metrics?.currentMemoryMb || '–'} MB
              </div>
              <div className="text-muted">Memory Usage</div>
            </div>
          </div>
          <div className="col-md-3">
            <div className="card text-center p-3">
              <div className="metric-value text-warning">
                {metrics?.leakedAllocations || 0}
              </div>
              <div className="text-muted">Leaked Allocations</div>
            </div>
          </div>
          <div className="col-md-3">
            <div className="card text-center p-3">
              <div className="metric-value text-info">
                {metrics?.threadCount || '–'}
              </div>
              <div className="text-muted">Thread Count</div>
            </div>
          </div>
          <div className="col-md-3">
            <div className="card text-center p-3">
              <div className="metric-value text-success">
                {metrics?.uptime ? formatUptime(metrics.uptime) : '–'}
              </div>
              <div className="text-muted">Uptime</div>
            </div>
          </div>
        </div>

        {/* Reactive Demo Section */}
        <div className="card mb-4">
          <div className="card-header bg-danger text-white">
            <h5 className="mb-0">Reactive Demo - Trigger Incidents</h5>
          </div>
          <div className="card-body">
            <p className="text-muted mb-4">
              Click buttons below to trigger incidents. SRE Agent will detect these via Azure Monitor alerts
              and perform automated triage, RCA, and remediation.
            </p>

            <div className="row g-3">
              {/* CPU Spike */}
              <div className="col-md-6 col-lg-3">
                <div className="card h-100">
                  <div className="card-body text-center">
                    <h6>CPU Spike</h6>
                    <p className="small text-muted">Triggers high CPU usage for 30s</p>
                    <button
                      className="btn btn-danger trigger-btn"
                      disabled={loading.cpu}
                      onClick={() => triggerScenario('/api/heavy-compute?durationSeconds=30&intensity=85', 'cpu')}
                    >
                      {loading.cpu ? 'Running...' : 'Trigger CPU Spike'}
                    </button>
                    {results.cpu && (
                      <div className={`mt-2 small ${results.cpu.success ? 'text-success' : 'text-danger'}`}>
                        Duration: {results.cpu.data?.durationSeconds?.toFixed(1)}s
                      </div>
                    )}
                  </div>
                </div>
              </div>

              {/* Memory Leak */}
              <div className="col-md-6 col-lg-3">
                <div className="card h-100">
                  <div className="card-body text-center">
                    <h6>Memory Leak</h6>
                    <p className="small text-muted">Allocates memory without releasing</p>
                    <button
                      className="btn btn-warning trigger-btn"
                      disabled={loading.memory}
                      onClick={() => triggerScenario('/api/memory-leak?allocationMb=50&iterations=5', 'memory')}
                    >
                      {loading.memory ? 'Allocating...' : 'Trigger Memory Leak'}
                    </button>
                    {results.memory && (
                      <div className={`mt-2 small ${results.memory.success ? 'text-success' : 'text-danger'}`}>
                        Leaked: {results.memory.data?.totalLeakedMb} MB
                      </div>
                    )}
                  </div>
                </div>
              </div>

              {/* Slow Query */}
              <div className="col-md-6 col-lg-3">
                <div className="card h-100">
                  <div className="card-body text-center">
                    <h6>Slow Query</h6>
                    <p className="small text-muted">Executes 10-second DB query</p>
                    <button
                      className="btn btn-info trigger-btn text-white"
                      disabled={loading.slowQuery}
                      onClick={() => triggerScenario('/api/slow-query?delaySeconds=10', 'slowQuery')}
                    >
                      {loading.slowQuery ? 'Querying...' : 'Trigger Slow Query'}
                    </button>
                    {results.slowQuery && (
                      <div className={`mt-2 small ${results.slowQuery.success ? 'text-success' : 'text-danger'}`}>
                        Delay: {results.slowQuery.data?.delaySeconds}s
                      </div>
                    )}
                  </div>
                </div>
              </div>

              {/* Error Burst */}
              <div className="col-md-6 col-lg-3">
                <div className="card h-100">
                  <div className="card-body text-center">
                    <h6>Error Burst</h6>
                    <p className="small text-muted">Generates 50 application errors</p>
                    <button
                      className="btn btn-dark trigger-btn"
                      disabled={loading.errors}
                      onClick={() => triggerScenario('/api/error-burst?count=50', 'errors')}
                    >
                      {loading.errors ? 'Generating...' : 'Trigger Error Burst'}
                    </button>
                    {results.errors && (
                      <div className={`mt-2 small text-danger`}>
                        Errors: {results.errors.data?.errorsGenerated}
                      </div>
                    )}
                  </div>
                </div>
              </div>
            </div>

            {/* Chaos Mode */}
            <div className="mt-4 text-center">
              <button
                className="btn btn-outline-danger btn-lg"
                disabled={loading.chaos}
                onClick={() => triggerScenario('/api/chaos?cpu=true&memory=true&errors=true', 'chaos')}
              >
                {loading.chaos ? 'Chaos Running...' : 'TRIGGER CHAOS MODE'}
              </button>
              <p className="small text-muted mt-2">Triggers CPU + Memory + Errors simultaneously</p>
            </div>
          </div>
        </div>

        {/* Cleanup Section */}
        <div className="card mb-4">
          <div className="card-header bg-success text-white">
            <h5 className="mb-0">Cleanup</h5>
          </div>
          <div className="card-body">
            <button
              className="btn btn-success"
              disabled={loading.cleanup}
              onClick={() => triggerScenario('/api/memory-leak', 'cleanup', 'DELETE')}
            >
              {loading.cleanup ? 'Cleaning...' : 'Clear Memory Leaks'}
            </button>
            {results.cleanup && (
              <span className="ms-3 text-success">
                Cleared {results.cleanup.data?.clearedCount} allocations
              </span>
            )}
          </div>
        </div>

        {/* Proactive Demo Info */}
        <div className="card mb-4">
          <div className="card-header bg-primary text-white">
            <h5 className="mb-0">Proactive Demo - Scheduled Checks</h5>
          </div>
          <div className="card-body">
            <p>
              SRE Agent performs scheduled checks for:
            </p>
            <ul>
              <li><strong>Security Compliance</strong> - NSG rules, SQL firewall, storage public access</li>
              <li><strong>Cost Optimization</strong> - Underutilized resources, orphaned disks, idle storage</li>
              <li><strong>Performance Review</strong> - Response time trends, error rates, SLO compliance</li>
              <li><strong>Availability Audit</strong> - Single points of failure, backup configs, geo-redundancy</li>
            </ul>
            <p className="text-muted">
              Configure scheduled tasks in the SRE Agent portal to run these checks automatically.
            </p>
          </div>
        </div>

        {/* API Documentation Link */}
        <div className="text-center mb-4">
          <a href={`${API_BASE}/swagger`} target="_blank" rel="noopener noreferrer" className="btn btn-outline-secondary">
            View API Documentation (Swagger)
          </a>
        </div>
      </div>

      {/* Footer */}
      <footer className="bg-light py-3 mt-4">
        <div className="container text-center text-muted">
          Azure SRE Agent Demo | For demonstration purposes only
        </div>
      </footer>
    </div>
  );
}

function formatUptime(uptime) {
  // Uptime comes as a TimeSpan string like "00:15:30.1234567"
  if (typeof uptime === 'string') {
    const parts = uptime.split(':');
    if (parts.length >= 3) {
      const hours = parseInt(parts[0]);
      const mins = parseInt(parts[1]);
      const secs = Math.floor(parseFloat(parts[2]));
      if (hours > 0) return `${hours}h ${mins}m`;
      if (mins > 0) return `${mins}m ${secs}s`;
      return `${secs}s`;
    }
  }
  return uptime;
}

export default App;
