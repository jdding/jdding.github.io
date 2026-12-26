// A plain visit keeps the list compact. A shared project link opens its example.
function openQuickstart(hash) {
  const section = document.getElementById(hash.slice(1));
  const details = section?.querySelector('.quickstart-details');
  if (details) details.open = true;
}

openQuickstart(location.hash);
window.addEventListener('hashchange', () => openQuickstart(location.hash));
document.querySelectorAll('.resource-picker a[href^="#"]').forEach(link => {
  // Selecting a previously collapsed example again may not fire hashchange.
  link.addEventListener('click', () => openQuickstart(link.hash));
});

document.querySelectorAll('.copy-commands').forEach(button => {
  const code = document.getElementById(button.getAttribute('aria-controls'));
  const status = button.parentElement.querySelector('[role="status"]');
  button.hidden = false;
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(code.textContent);
      status.textContent = 'Commands copied.';
    } catch {
      window.getSelection().selectAllChildren(code);
      status.textContent = 'Commands selected. Use Copy on your device.';
    }
  });
  button.closest('details').addEventListener('toggle', () => { status.textContent = ''; });
});
