
document.querySelectorAll('.toast-note').forEach(n => setTimeout(() => n.remove(), 4000));

document.querySelectorAll('[data-scroll]').forEach(button => button.addEventListener('click', () => {
    const rail = document.getElementById(button.dataset.scroll);
    rail.scrollBy({ left: rail.clientWidth * 0.8 * Number(button.dataset.dir), behavior: 'smooth' });
}));

document.querySelectorAll('[data-autosubmit]').forEach(el =>
    el.addEventListener('change', () => el.form.requestSubmit()));
