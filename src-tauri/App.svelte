<script>
  import { invoke } from '@tauri-apps/api/tauri';
  let scanResult = '';
  let isScanning = false;
  let error = '';

  async function startScan() {
    isScanning = true;
    error = '';
    scanResult = '';

    try {
      const result = await invoke('run_clawhunter_scan');
      scanResult = result;
    } catch (e) {
      error = `Scan failed: ${e}`;
    } finally {
      isScanning = false;
    }
  }
</script>

<main class="container mx-auto p-8 bg-gray-900 text-white min-h-screen">
  <h1 class="text-4xl font-bold text-center mb-8 text-cyan-400">
    CYBERDUDEBIVASH ClawHunter™
  </h1>

  <p class="text-center text-gray-300 mb-6">
    Enterprise Kilobyte-Agent Slayer — Detect & Neutralize Claw-family threats
  </p>

  <div class="flex justify-center mb-8">
    <button
      on:click={startScan}
      disabled={isScanning}
      class="px-8 py-4 bg-red-600 hover:bg-red-700 text-white font-bold rounded-lg shadow-lg transition disabled:opacity-50 disabled:cursor-not-allowed"
    >
      {isScanning ? 'Scanning...' : 'RUN FULL SCAN'}
    </button>
  </div>

  {#if error}
    <div class="bg-red-900/50 border border-red-500 text-red-200 p-4 rounded mb-6">
      {error}
    </div>
  {/if}

  {#if scanResult}
    <div class="bg-gray-800 p-6 rounded-lg border border-cyan-700 whitespace-pre-wrap font-mono text-sm">
      {scanResult}
    </div>
  {/if}

  <footer class="mt-12 text-center text-gray-500 text-sm">
    © 2026–Eternal CYBERDUDEBIVASH Pvt Ltd • Real Cyber. No Bullshit.
  </footer>
</main>

<style>
  :global(body) {
    margin: 0;
    font-family: 'Segoe UI', system-ui, sans-serif;
    background: #0f0f17;
  }
</style>