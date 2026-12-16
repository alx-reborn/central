// A scanned QR code lands here with the secret after "#": submit it and drop it from the URL.
const secret = location.hash.slice(1);
if (secret) {
  history.replaceState(null, "", location.pathname);
  document.getElementById("secret").value = secret;
  document.getElementById("login").submit();
}

// "Scan QR": the camera takes a photo, which works over plain HTTP, where a live
// camera is not allowed. Only the secret is used: the scanned address is never opened.
const photo = document.getElementById("photo");
photo?.addEventListener("change", async () => {
  const problem = document.getElementById("scan-problem");
  problem.hidden = true;
  try {
    const image = await createImageBitmap(photo.files[0]);
    const scale = Math.min(1, 1200 / Math.max(image.width, image.height));
    const canvas = document.createElement("canvas");
    canvas.width = Math.round(image.width * scale);
    canvas.height = Math.round(image.height * scale);
    const context = canvas.getContext("2d");
    context.drawImage(image, 0, 0, canvas.width, canvas.height);
    const { data } = context.getImageData(0, 0, canvas.width, canvas.height);
    const found = jsQR(data, canvas.width, canvas.height)?.data.split("/login#")[1];
    if (!found) throw new Error("no sign-in QR in the photo");
    document.getElementById("secret").value = found;
    document.getElementById("login").submit();
  } catch {
    problem.hidden = false;
    photo.value = "";
  }
});
