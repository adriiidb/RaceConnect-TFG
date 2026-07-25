const BASE_URL = "https://raceconect-tfg-backend.onrender.com";

document.getElementById("link-jugadores").href            = BASE_URL + "/api/jugadores";
document.getElementById("link-circuitos").href            = BASE_URL + "/api/circuitos";
document.getElementById("link-clubes").href               = BASE_URL + "/api/clubes";
document.getElementById("link-participaciones").href      = BASE_URL + "/api/participacion-carreras";
document.getElementById("link-coches").href               = BASE_URL + "/api/coches";
document.getElementById("link-campeonatos").href          = BASE_URL + "/api/campeonatos";
document.getElementById("link-carreras-campeonatos").href = BASE_URL + "/api/carreras-campeonatos";
document.getElementById("link-participantes-campeonatos").href = BASE_URL + "/api/participantes-campeonatos";
document.getElementById("link-logros").href               = BASE_URL + "/api/logros";
document.getElementById("link-carreras").href             = BASE_URL + "/api/carreras";

document.getElementById("link-jugadores-clubId").href   = BASE_URL + "/api/jugadores/clubId/{clubId}";
document.getElementById("link-campeonatos-clubId").href = BASE_URL + "/api/campeonatos/clubId/{clubId}";
document.getElementById("link-circuitos-clubId").href   = BASE_URL + "/api/circuitos/clubId/{clubId}";
document.getElementById("link-carreras-clubId").href    = BASE_URL + "/api/carreras/clubId/{clubId}";
document.getElementById("link-coches-clubId").href      = BASE_URL + "/api/coches/clubId/{clubId}";
document.getElementById("link-participaciones-carreraId").href = BASE_URL + "/api/participacion-carreras/carreraId/{carreraId}";
document.getElementById("link-carreras-campeonatos-campeonatoId").href = BASE_URL + "/api/carreras-campeonatos/campeonato/{campeonatoId}";
document.getElementById("link-participantes-campeonatos-campeonatoId").href = BASE_URL + "/api/participantes-campeonatos/campeonato/{campeonatoId}";

document.getElementById("link-logros-jugadorId").href   = BASE_URL + "/api/logros/jugadorId/{jugadorId}";

document.getElementById("base-url-display").textContent = BASE_URL;

function toggleJson(btn) {
  const panel = btn.closest('.endpoint').querySelector('.json-panel');
  const isOpen = panel.classList.toggle('open');
  btn.classList.toggle('open', isOpen);
  btn.childNodes[0].textContent = isOpen ? ' Ocultar ' : ' Ver JSON ';
}

function copyJson(btn) {
  const pre = btn.closest('.json-inner').querySelector('pre');
  navigator.clipboard.writeText(pre.innerText).then(() => {
    btn.textContent = ' Copiado ';
    setTimeout(() => btn.textContent = ' Copiar ', 2000);
  });
}
