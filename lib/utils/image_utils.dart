/// Ajoute des transformations Cloudinary à une URL :
/// largeur maximale + qualité et format automatiques (images plus légères).
String cloudinaryResize(String url, {int width = 800}) {
  const marker = '/image/upload/';
  if (!url.contains(marker)) return url;
  return url.replaceFirst(marker, '$marker' 'w_$width,q_auto,f_auto/');
}