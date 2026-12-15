
const searchForm = document.getElementById('flight-form');
const reservationForm = document.getElementById('reservation-form');
const results = document.getElementById('flight-results');
const searchMessage = document.getElementById('search-message');
const message = document.getElementById('form-message');
const panel = document.getElementById('reservation-panel');

const origin = document.getElementById('origin');
const destination = document.getElementById('destination');
const dateInput = document.getElementById('date');
const flightType = document.getElementById('flight-type');

let vuelos = [];
let selectedFlight = null;

// Evitar fechas anteriores al dia actual

const today = new Date();

dateInput.min = new Date(
    today.getTime() - today.getTimezoneOffset() * 60000
).toISOString().slice(0, 10);

// Proteger los textos mostrados en HTML

function escapeHTML(value) {
    return String(value ?? '').replace(/[&<>"']/g, char => ({
        '&': '&amp;',
        '<': '&lt;',
        '>': '&gt;',
        '"': '&quot;',
        "'": '&#39;'
    })[char]);
}

// Consultar vuelos desde PostgreSQL

async function cargarVuelos() {

    searchMessage.textContent = 'Consultando vuelos...';

    try {

        const response = await fetch('api/vuelos.php', {
            cache: 'no-store'
        });

        const data = await response.json();

        if (!response.ok || !data.success) {
            throw new Error('No fue posible consultar los vuelos.');
        }

        vuelos = data.vuelos;

        cargarAeropuertos();
        mostrarVuelos();

        searchMessage.textContent = '';

    } catch (error) {

        searchMessage.textContent = error.message;

    }
}

// Cargar origenes y destinos

function cargarAeropuertos() {

    const origenes = new Map();
    const destinos = new Map();

    const previousOrigin = origin.value;
    const previousDestination = destination.value;

    vuelos.forEach(vuelo => {

        origenes.set(
            vuelo.origen_iata,
            vuelo.origen
        );

        destinos.set(
            vuelo.destino_iata,
            vuelo.destino
        );

    });

    origin.replaceChildren(
        new Option('Todos los orígenes', '')
    );

    destination.replaceChildren(
        new Option('Todos los destinos', '')
    );

    origenes.forEach((ciudad, codigo) => {

        origin.add(
            new Option(`${ciudad} (${codigo})`, codigo)
        );

    });

    destinos.forEach((ciudad, codigo) => {

        destination.add(
            new Option(`${ciudad} (${codigo})`, codigo)
        );

    });

    if (origenes.has(previousOrigin)) {
        origin.value = previousOrigin;
    }

    if (destinos.has(previousDestination)) {
        destination.value = previousDestination;
    }
}

// Filtrar y mostrar vuelos

function mostrarVuelos() {

    const filtrados = vuelos.filter(vuelo => {

        return (
            (!origin.value ||
                vuelo.origen_iata === origin.value) &&

            (!destination.value ||
                vuelo.destino_iata === destination.value) &&

            (!dateInput.value ||
                vuelo.fecha_salida === dateInput.value) &&

            (!flightType.value ||
                vuelo.tipo_vuelo === flightType.value)
        );

    });

    results.innerHTML = '';

    document.getElementById('flight-count').textContent =
        `${filtrados.length} vuelos encontrados`;

    if (filtrados.length === 0) {

        results.textContent =
            'No hay vuelos que coincidan con tu búsqueda.';

        return;
    }

    filtrados.forEach(vuelo => {

        const card = document.createElement('article');

        card.className = 'flight-card';

        card.innerHTML = `
            <div class="flight-top">

                <div>
                    <strong>${escapeHTML(vuelo.aerolinea)}</strong>
                    <span>${escapeHTML(vuelo.numero_vuelo)}</span>
                </div>

                <span class="flight-type">
                    ${escapeHTML(vuelo.tipo_vuelo)}
                </span>

            </div>

            <div class="flight-route">

                <div>
                    <strong>
                        ${escapeHTML(vuelo.hora_salida.slice(0, 5))}
                    </strong>
                    <h3>${escapeHTML(vuelo.origen_iata)}</h3>
                    <p>${escapeHTML(vuelo.origen)}</p>
                </div>

                <div class="flight-path">
                    <span>✈</span>
                    <small>${escapeHTML(vuelo.fecha_salida)}</small>
                </div>

                <div class="flight-arrival">
                    <strong>
                        ${escapeHTML(vuelo.hora_llegada.slice(0, 5))}
                    </strong>
                    <h3>${escapeHTML(vuelo.destino_iata)}</h3>
                    <p>${escapeHTML(vuelo.destino)}</p>
                    <small>${escapeHTML(vuelo.fecha_llegada)}</small>
                </div>

            </div>

            <div class="flight-details">
                Aeronave: ${escapeHTML(vuelo.aeronave)}
            </div>

            <div class="flight-bottom">

                <span class="flight-availability">
                    ${escapeHTML(vuelo.lugares_disponibles)}
                    lugares disponibles
                </span>

                <button type="button" class="search-button">
                    Seleccionar
                </button>

            </div>
        `;

        card.querySelector('button').addEventListener(
            'click',
            () => seleccionarVuelo(vuelo)
        );

        results.appendChild(card);

    });
}

// Buscar vuelos

searchForm.addEventListener('submit', event => {

    event.preventDefault();

    selectedFlight = null;
    panel.hidden = true;
    message.textContent = '';

    mostrarVuelos();

});

// Seleccionar un vuelo

function seleccionarVuelo(vuelo) {

    selectedFlight = vuelo;

    panel.hidden = false;

    document.getElementById('selected-flight').textContent =
        `${vuelo.numero_vuelo} | ` +
        `${vuelo.origen} - ${vuelo.destino} | ` +
        `${vuelo.fecha_salida}`;

    message.textContent = '';

    panel.scrollIntoView({
        behavior: 'smooth',
        block: 'center'
    });

}

// Registrar reservacion

reservationForm.addEventListener('submit', async event => {

    event.preventDefault();

    if (!selectedFlight) {

        message.textContent =
            'Primero debes seleccionar un vuelo.';

        return;
    }

    const button = reservationForm.querySelector('button');

    button.disabled = true;

    message.className = 'form-message';

    message.textContent = 'Registrando reservación...';

    try {

        const response = await fetch('api/reservas.php', {

            method: 'POST',

            headers: {
                'Content-Type': 'application/json'
            },

            body: JSON.stringify({

                nombre: document.getElementById('name').value.trim(),

                correo: document.getElementById('email').value.trim(),

                telefono: document.getElementById('phone').value.trim(),

                id_vuelo: selectedFlight.id_vuelo

            })

        });

        const data = await response.json();

        if (!response.ok || !data.success) {

            throw new Error(
                data.message ||
                'No fue posible registrar la reservación.'
            );

        }

        message.className = 'form-message success-message';

        message.textContent =
            `¡Reservación registrada correctamente! ` +
            `Número de reservación: ${data.id_reserva}. ` +
            `Estado: ${data.estado}.`;

        reservationForm.reset();

        selectedFlight = null;

        panel.hidden = true;

        await cargarVuelos();

    } catch (error) {

        message.className = 'form-message error-message';

        message.textContent = error.message;

    } finally {

        button.disabled = false;

    }

});

// Año del pie de pagina

document.getElementById('year').textContent =
    new Date().getFullYear();

// Menu de navegacion

const menu = document.querySelector('.menu-toggle');
const nav = document.querySelector('.nav');

menu.addEventListener('click', () => {

    const open = nav.classList.toggle('open');

    menu.setAttribute('aria-expanded', String(open));

});

nav.querySelectorAll('a').forEach(link => {

    link.addEventListener('click', () => {

        nav.classList.remove('open');

        menu.setAttribute('aria-expanded', 'false');

    });

});

// Cargar vuelos al abrir la pagina

cargarVuelos();
