// A scanned QR code lands here with the secret after "#": submit it and drop it from the URL.
const secret = location.hash.slice(1);
if (secret) {
  history.replaceState(null, "", location.pathname);
  document.getElementById("secret").value = secret;
  document.getElementById("login").submit();
}
