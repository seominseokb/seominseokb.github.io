(() => {
  const article = document.querySelector('article');
  if (!article) return;

  const isImageBlock = (node) => {
    if (node.nodeType !== Node.ELEMENT_NODE) return false;
    if (node.tagName === 'IMG') return true;
    return node.tagName === 'P'
      && node.querySelectorAll('img').length === 1
      && Array.from(node.childNodes).every((child) =>
        child.nodeType === Node.TEXT_NODE ? !child.textContent.trim() : child === node.querySelector('img')
      );
  };

  const children = Array.from(article.children);
  for (let i = 0; i < children.length;) {
    if (!isImageBlock(children[i])) { i += 1; continue; }

    const blocks = [children[i]];
    let next = i + 1;
    while (next < children.length && isImageBlock(children[next])) {
      blocks.push(children[next]);
      next += 1;
    }
    if (blocks.length < 2) { i = next; continue; }

    const gallery = document.createElement('div');
    gallery.className = 'post-gallery';
    gallery.setAttribute('role', 'region');
    gallery.setAttribute('aria-label', '이미지 갤러리');
    gallery.setAttribute('tabindex', '0');
    gallery.setAttribute('aria-roledescription', '캐러셀');

    blocks.forEach((block, index) => {
      const slide = document.createElement('figure');
      slide.className = 'post-gallery__slide';
      slide.setAttribute('role', 'group');
      slide.setAttribute('aria-roledescription', '슬라이드');
      slide.setAttribute('aria-label', `${index + 1} / ${blocks.length}`);
      const image = block.tagName === 'IMG' ? block : block.querySelector('img');
      slide.append(image);
      gallery.append(slide);
    });

    blocks[0].replaceWith(gallery);
    blocks.slice(1).forEach((block) => block.remove());
    i = next;
  }
})();
