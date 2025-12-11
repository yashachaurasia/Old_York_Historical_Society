// app/assets/javascripts/research.js
// Research & Analytics Charts

(function() {
  'use strict';
  
  // Prevent multiple initializations
  if (window.researchChartsInitialized) {
    console.log('ℹ️ Research charts already initialized, skipping...');
    return;
  }
  
  function initializeResearchCharts() {
    console.log('📊 Initializing research charts...');
    
    // Case Volume Over Time Chart
    const caseVolumeCanvas = document.getElementById('caseVolumeChart');
    if (caseVolumeCanvas) {
      try {
        const rawData = caseVolumeCanvas.dataset.chartData;
        console.log('Raw case volume data:', rawData);
        const caseVolumeData = JSON.parse(rawData);
        console.log('Parsed case volume data:', caseVolumeData);
        
        new Chart(caseVolumeCanvas, {
          type: 'line',
          data: {
            labels: Object.keys(caseVolumeData),
            datasets: [{
              label: 'Number of Cases',
              data: Object.values(caseVolumeData),
              borderColor: '#667eea',
              backgroundColor: 'rgba(102, 126, 234, 0.1)',
              tension: 0.4
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
              y: {
                beginAtZero: true,
                title: {
                  display: true,
                  text: 'Number of Cases'
                }
              },
              x: {
                title: {
                  display: true,
                  text: 'Year'
                }
              }
            }
          }
        });
        console.log('✅ Case volume chart initialized');
      } catch (error) {
        console.error('❌ Error initializing case volume chart:', error);
      }
    }

    // Top Accusations Chart
    const accusationsCanvas = document.getElementById('accusationsChart');
    if (accusationsCanvas) {
      try {
        const accusationsData = JSON.parse(accusationsCanvas.dataset.chartData);
        console.log('Accusations data:', accusationsData);
        
        new Chart(accusationsCanvas, {
          type: 'bar',
          data: {
            labels: Object.keys(accusationsData),
            datasets: [{
              label: 'Number of Cases',
              data: Object.values(accusationsData),
              backgroundColor: '#e74c3c'
            }]
          },
          options: {
            indexAxis: 'y',
            responsive: true,
            maintainAspectRatio: false,
            scales: {
              x: {
                beginAtZero: true,
                title: {
                  display: true,
                  text: 'Number of Cases'
                }
              }
            }
          }
        });
        console.log('✅ Accusations chart initialized');
      } catch (error) {
        console.error('❌ Error initializing accusations chart:', error);
      }
    }

    // Verdict Breakdown Chart
    const verdictCanvas = document.getElementById('verdictChart');
    if (verdictCanvas) {
      try {
        const verdictData = JSON.parse(verdictCanvas.dataset.chartData);
        console.log('Verdict data:', verdictData);
        
        new Chart(verdictCanvas, {
          type: 'pie',
          data: {
            labels: Object.keys(verdictData),
            datasets: [{
              data: Object.values(verdictData),
              backgroundColor: [
                '#3498db', '#2ecc71', '#f39c12', '#e74c3c', 
                '#9b59b6', '#1abc9c', '#34495e', '#95a5a6'
              ]
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
              legend: {
                position: 'right'
              }
            }
          }
        });
        console.log('✅ Verdict chart initialized');
      } catch (error) {
        console.error('❌ Error initializing verdict chart:', error);
      }
    }

    // Sentencing Chart
    const sentencingCanvas = document.getElementById('sentencingChart');
    if (sentencingCanvas) {
      try {
        const sentencingData = JSON.parse(sentencingCanvas.dataset.chartData);
        console.log('Sentencing data:', sentencingData);
        
        new Chart(sentencingCanvas, {
          type: 'bar',
          data: {
            labels: Object.keys(sentencingData),
            datasets: [{
              label: 'Average Fine (£/s/d)',
              data: Object.values(sentencingData),
              backgroundColor: '#f39c12'
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
              y: {
                beginAtZero: true,
                title: {
                  display: true,
                  text: 'Average Fine (£/s/d)'
                }
              }
            }
          }
        });
        console.log('✅ Sentencing chart initialized');
      } catch (error) {
        console.error('❌ Error initializing sentencing chart:', error);
      }
    }

    // Repeat Defendants Chart
    const repeatDefendantsCanvas = document.getElementById('repeatDefendantsChart');
    if (repeatDefendantsCanvas) {
      try {
        const repeatData = JSON.parse(repeatDefendantsCanvas.dataset.chartData);
        console.log('Repeat defendants data:', repeatData);
        
        new Chart(repeatDefendantsCanvas, {
          type: 'bar',
          data: {
            labels: Object.keys(repeatData),
            datasets: [{
              label: 'Number of Cases as Defendant',
              data: Object.values(repeatData),
              backgroundColor: '#e74c3c'
            }]
          },
          options: {
            indexAxis: 'y',
            responsive: true,
            maintainAspectRatio: false,
            scales: {
              x: {
                beginAtZero: true,
                title: {
                  display: true,
                  text: 'Number of Cases as Defendant'
                }
              }
            }
          }
        });
        console.log('✅ Repeat defendants chart initialized');
      } catch (error) {
        console.error('❌ Error initializing repeat defendants chart:', error);
      }
    }

    // Court Workload Chart
    const courtWorkloadCanvas = document.getElementById('courtWorkloadChart');
    if (courtWorkloadCanvas) {
      try {
        const courtData = JSON.parse(courtWorkloadCanvas.dataset.chartData);
        console.log('Court workload data:', courtData);
        
        new Chart(courtWorkloadCanvas, {
          type: 'bar',
          data: {
            labels: Object.keys(courtData),
            datasets: [{
              label: 'Number of Cases',
              data: Object.values(courtData),
              backgroundColor: '#9b59b6'
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
              y: {
                beginAtZero: true,
                title: {
                  display: true,
                  text: 'Number of Cases'
                }
              }
            }
          }
        });
        console.log('✅ Court workload chart initialized');
      } catch (error) {
        console.error('❌ Error initializing court workload chart:', error);
      }
    }
    
    console.log('✅ All research charts ready');
  }

  // Initialize with retry logic for Turbo compatibility
  let initAttempts = 0;
  const MAX_ATTEMPTS = 10;

  function safeInitialize() {
    initAttempts++;
    
    // Check if Chart.js is loaded
    if (typeof Chart === 'undefined') {
      if (initAttempts < MAX_ATTEMPTS) {
        console.log(`⏳ Chart.js not yet loaded, retrying... (attempt ${initAttempts}/${MAX_ATTEMPTS})`);
        setTimeout(safeInitialize, 50);
      } else {
        console.error('❌ Chart.js failed to load');
      }
      return;
    }
    
    // Check if any chart canvases exist
    const hasCharts = document.querySelector('[id$="Chart"]');
    if (!hasCharts) {
      console.log('ℹ️ No charts found on this page');
      return;
    }
    
    // Destroy existing charts to prevent duplicates
    if (Chart.instances) {
      Object.values(Chart.instances).forEach(instance => {
        if (instance && typeof instance.destroy === 'function') {
          instance.destroy();
        }
      });
    }
    
    initializeResearchCharts();
    initAttempts = 0; // Reset for next page load
  }

  // Handle Turbo page loads (Turbo 7+)
  document.addEventListener('turbo:load', function() {
    console.log('🔄 Turbo load detected');
    window.researchChartsInitialized = false; // Reset flag
    setTimeout(safeInitialize, 0);
  });

  // Handle Turbolinks page loads (older Rails apps)
  document.addEventListener('turbolinks:load', function() {
    console.log('🔄 Turbolinks load detected');
    window.researchChartsInitialized = false; // Reset flag
    setTimeout(safeInitialize, 0);
  });

  // Fallback for non-Turbo apps
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', safeInitialize);
  } else {
    setTimeout(safeInitialize, 0);
  }
  
  // Mark as initialized
  window.researchChartsInitialized = true;
  
})();