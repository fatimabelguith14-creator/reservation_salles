/// Ajoute des transformations Cloudinary à une URL :
/// largeur maximale + qualité et format automatiques (images plus légères).
String cloudinaryResize(String url, {int width = 800}) {
  const marker = '/image/upload/';
  if (!url.contains(marker)) return url;
  return url.replaceFirst(marker, '$marker' 'w_$width,q_auto,f_auto/');
}

/// Version floutée d'une image Cloudinary (idéal pour un fond d'écran).
/// [blur] : intensité du flou, de 100 (léger) à 2000 (très flou).
String cloudinaryBlur(String url, {int width = 1200, int blur = 800}) {
  const marker = '/image/upload/';
  if (!url.contains(marker)) return url;
  return url.replaceFirst(
      marker, '$marker' 'w_$width,e_blur:$blur,q_auto,f_auto/');
}