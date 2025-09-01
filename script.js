document.addEventListener("click", (e) => {
  if (e.target.matches("button[data-model]")) {
    const model = e.target.getAttribute("data-model");
    alert("Merci ! Un conseiller vous recontactera pour: " + model);
    console.log("[Lead] modèle:", model, "timestamp:", new Date().toISOString());
  }
});
