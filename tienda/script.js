document.addEventListener('DOMContentLoaded', () => {

  const SUPABASE_URL = 'https://keakovhpnyowzwefmugg.supabase.co';
  const SUPABASE_KEY = 'sb_publishable_0y7Yorc1-h88lQDzAXxocA_t4XWFpP0';
  const PRODUCTOS_URL = `${SUPABASE_URL}/rest/v1/productos?select=*&order=id`;

  const WHATSAPP_NUMBER = '573226253341';

  const waIconSVG = `<svg viewBox="0 0 24 24"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347z"/><path d="M12 0C5.373 0 0 5.373 0 12c0 2.124.554 4.118 1.524 5.855L0 24l6.29-1.502A11.945 11.945 0 0012 24c6.627 0 12-5.373 12-12S18.627 0 12 0zm0 21.818a9.797 9.797 0 01-5.001-1.367l-.36-.213-3.733.891.936-3.625-.235-.373A9.791 9.791 0 012.182 12C2.182 6.57 6.57 2.182 12 2.182S21.818 6.57 21.818 12 17.43 21.818 12 21.818z"/></svg>`;

  const grid = document.querySelector('.grid');
  let productos = [];

  const esc = (texto) => String(texto ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');

  const normalizarCategoria = (texto) => {
    const limpio = String(texto ?? '')
      .normalize('NFD')
      .replace(/[̀-ͯ]/g, '')
      .trim()
      .toLowerCase();
    return limpio.startsWith('belic') ? 'belicas' : 'importadas';
  };

  const precioEnMiles = (precio) => {
    const miles = Number(precio || 0) / 1000;
    return Number.isInteger(miles) ? String(miles) : miles.toFixed(1).replace('.', ',');
  };

  fetch(PRODUCTOS_URL, { headers: { apikey: SUPABASE_KEY } })
    .then(res => {
      if (!res.ok) throw new Error(`Supabase respondió ${res.status}`);
      return res.json();
    })
    .then(filas => {
      productos = filas.map(fila => {
        const imagenes = (Array.isArray(fila.imagenes) ? fila.imagenes : [])
          .filter(url => typeof url === 'string' && url.trim() !== '');
        if (imagenes.length === 0 && fila.imagen1) imagenes.push(fila.imagen1);

        return {
          id: fila.id,
          nombre: fila.nombre || 'Sin nombre',
          precio: fila.precio,
          agotado: fila.disponible === false || Number(fila.stock || 0) <= 0,
          categoria: normalizarCategoria(fila.categoria),
          estilo: fila.estilo || fila.descripcion || '',
          etiqueta: fila.promocion || fila.etiqueta || '',
          imagenes,
        };
      });

      grid.innerHTML = productos.length
        ? productos.map(construirTarjetaHTML).join('')
        : '<p style="color:#888;grid-column:1/-1;text-align:center;padding:40px 0;">Pronto llegan nuevas gorras.</p>';

      inicializarFiltros();
      inicializarModal();
    })
    .catch(error => {
      console.error('Error leyendo el catálogo:', error);
      grid.innerHTML = '<p style="color:#888;grid-column:1/-1;text-align:center;">No se pudo cargar el catálogo. Intenta recargar la página.</p>';
    });

  function construirTarjetaHTML(producto, indice) {
    const agotado = producto.agotado;
    const imgPrincipal = producto.imagenes[0] || '';
    const waTexto = encodeURIComponent(`Hola, me interesa la gorra ${producto.nombre}`);

    return `
  <div class="card" data-category="${producto.categoria}" data-id="${esc(producto.id)}" data-index="${indice}">
    <div class="card-img">
      ${producto.etiqueta ? `<span class="card-slot-label">${esc(producto.etiqueta)}</span>` : ''}
      <span class="card-stock-badge" style="${agotado ? 'background-color:#ff3333;color:#fff;' : ''}">${agotado ? 'Agotado' : 'En Stock'}</span>
      <img src="${esc(imgPrincipal)}" alt="${esc(producto.nombre)}" loading="lazy">
    </div>
    <div class="card-body">
      <div class="card-name">${esc(producto.nombre)}</div>
      <div class="card-style">${esc(producto.estilo)}</div>
      <div class="card-price">$ ${precioEnMiles(producto.precio)} MIL</div>
      <a class="btn-wa-full" href="https://wa.me/${WHATSAPP_NUMBER}?text=${waTexto}" target="_blank"
         style="${agotado ? 'background-color:#333;color:#888;pointer-events:none;' : ''}">
        ${waIconSVG}
        ${agotado ? 'Agotado' : 'Escribir por la mía'}
      </a>
    </div>
  </div>`;
  }

  function inicializarFiltros() {
    const buttons = document.querySelectorAll('.filter-btn');
    const cards = document.querySelectorAll('.card');

    buttons.forEach(button => {
      button.addEventListener('click', () => {
        buttons.forEach(btn => btn.classList.remove('active'));
        button.classList.add('active');

        const filter = button.getAttribute('data-filter');

        cards.forEach(card => {
          const category = card.getAttribute('data-category');
          if (filter === 'all' || filter === category) {
            card.classList.remove('hide');
          } else {
            card.classList.add('hide');
          }
        });
      });
    });
  }

  function inicializarModal() {
    const modal = document.getElementById('productModal');
    const modalImg = document.getElementById('modalImg');
    const modalTitle = document.getElementById('modalTitle');
    const modalPrice = document.getElementById('modalPrice');

    const closeModal = document.getElementById('closeModal');
    const prevBtn = document.getElementById('prevBtn');
    const nextBtn = document.getElementById('nextBtn');

    const cards = document.querySelectorAll('.card');

    let imagenesActuales = [];
    let indexActual = 0;

    cards.forEach(card => {
      const imgContainer = card.querySelector('.card-img');
      if (!imgContainer) return;

      imgContainer.addEventListener('click', () => {
        const producto = productos[Number(card.getAttribute('data-index'))];
        if (!producto || producto.imagenes.length === 0) return;

        imagenesActuales = producto.imagenes;
        indexActual = 0;

        modalTitle.innerText = card.querySelector('.card-name').innerText;
        modalPrice.innerText = card.querySelector('.card-price').innerText;
        modalImg.src = imagenesActuales[indexActual];

        const soloUnaImagen = imagenesActuales.length <= 1;
        prevBtn.style.display = soloUnaImagen ? 'none' : 'flex';
        nextBtn.style.display = soloUnaImagen ? 'none' : 'flex';

        modal.classList.add('active');
      });
    });

    const mostrarSiguiente = () => {
      if (imagenesActuales.length <= 1) return;
      indexActual = (indexActual + 1) % imagenesActuales.length;
      modalImg.src = imagenesActuales[indexActual];
    };

    const mostrarAnterior = () => {
      if (imagenesActuales.length <= 1) return;
      indexActual = (indexActual - 1 + imagenesActuales.length) % imagenesActuales.length;
      modalImg.src = imagenesActuales[indexActual];
    };

    nextBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      mostrarSiguiente();
    });

    prevBtn.addEventListener('click', (e) => {
      e.stopPropagation();
      mostrarAnterior();
    });

    closeModal.addEventListener('click', () => modal.classList.remove('active'));

    modal.addEventListener('click', (e) => {
      if (e.target === modal) modal.classList.remove('active');
    });

    document.addEventListener('keydown', (e) => {
      if (!modal.classList.contains('active')) return;
      if (e.key === 'ArrowRight') mostrarSiguiente();
      if (e.key === 'ArrowLeft') mostrarAnterior();
      if (e.key === 'Escape') modal.classList.remove('active');
    });
  }

});
