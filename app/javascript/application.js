// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "Chart.bundle"
import "chartkick"

document.addEventListener("DOMContentLoaded", () => {
  console.log("DEBUG: after imports");
  console.log("DEBUG: window.Chartkick =", window.Chartkick);
  console.log("DEBUG: window.Chart =", window.Chart);
});