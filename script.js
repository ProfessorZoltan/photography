const tabs = document.getElementById("tabs");
const gallery = document.getElementById("gallery");

function show(id) {
  const collection = COLLECTIONS.find(c => c.id === id) || COLLECTIONS[0];

  for (const link of tabs.children) {
    link.classList.toggle("active", link.dataset.id === collection.id);
  }

  gallery.innerHTML = "";
  if (collection.photos.length === 0) {
    gallery.innerHTML = '<p class="empty">No photos yet.</p>';
    return;
  }

  collection.photos.forEach((file, i) => {
    const img = document.createElement("img");
    img.src = collection.folder + "/" + encodeURIComponent(file);
    img.alt = collection.title + ", photo " + (i + 1);
    img.loading = "lazy";
    gallery.appendChild(img);
  });
}

for (const c of COLLECTIONS) {
  const link = document.createElement("a");
  link.href = "#" + c.id;
  link.dataset.id = c.id;
  link.textContent = c.title;
  tabs.appendChild(link);
}

window.addEventListener("hashchange", () => show(location.hash.slice(1)));
show(location.hash.slice(1));
