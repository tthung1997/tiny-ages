// @open tools/art/dist/industrial_buildings_canvas.png
// @canvas 384x80

var BRICK = ['#874638', '#b0634b', '#d0805a'];
var SLATE = ['#343f52', '#50657a', '#7b94a2'];
var STONE = ['#867469', '#b29a83', '#ded0a9'];
var OAK = ['#65443c', '#9d6949', '#d9a46e'];
var IRON = ['#38404c', '#5f6c77', '#9ca7a1'];
var INSET = '#2a2433';
var AMBER = '#efb66a';
var LAMP = '#ffdb91';

function wall(b, x, y, w, h, tone) {
  b.rect(x, y, w, h, BRICK[tone]);
  b.rect(x, y, 1, h, BRICK[Math.min(2, tone + 1)]);
  b.rect(x + w - 2, y, 2, h, BRICK[0]);
  for (var row = 3; row < h; row += 4) {
    for (var i = 3 + (row % 8 ? 0 : 4); i < w - 4; i += 9) {
      b.rect(x + i, y + row, 4, 1, BRICK[tone === 0 ? 1 : tone - 1]);
    }
  }
}

function pitchedRoof(b, left, right, ridge, top, eave) {
  for (var x = left; x <= right; x++) {
    var slope = x <= ridge ? (ridge - x) / (ridge - left) : (x - ridge) / (right - ridge);
    var y = top + Math.floor(slope * (eave - top));
    b.rect(x, y, 1, eave - y + 2, SLATE[x <= ridge ? 1 : 0]);
    b.px(x, y, SLATE[x <= ridge ? 2 : 1]);
    if (y + 3 < eave && x % 5 < 3) b.px(x, y + 3, SLATE[0]);
  }
  b.rect(left, eave + 1, right - left + 1, 1, SLATE[0]);
}

function opening(b, x, y, w, bottom, arched) {
  var shoulder = y + (arched ? 4 : 0);
  b.rect(x - 1, shoulder, w + 2, bottom - shoulder, STONE[1]);
  if (arched) {
    b.ell(x + (w - 1) / 2, shoulder, (w + 1) / 2, 6, STONE[2]);
    b.ell(x + (w - 1) / 2, shoulder, (w - 1) / 2, 4, INSET);
  } else {
    b.rect(x - 2, y - 2, w + 4, 2, STONE[2]);
  }
  b.rect(x, shoulder, w, bottom - shoulder, INSET);
}

function windowPane(b, x, y, w, h) {
  b.rect(x, y, w, h, INSET);
  b.rect(x + 1, y + 1, w - 2, h - 2, AMBER);
  b.rect(x + 1, y + 1, w - 2, 1, LAMP);
  b.rect(x + Math.floor(w / 2), y + 1, 1, h - 2, OAK[0]);
  b.rect(x + 1, y + Math.floor(h / 2), w - 2, 1, OAK[0]);
  b.rect(x - 1, y + h, w + 2, 1, STONE[2]);
}

function stack(b, x, y, h) {
  wall(b, x + 1, y + 2, 6, h - 2, 1);
  b.rect(x, y, 8, 2, BRICK[0]);
  b.rect(x, y, 8, 1, BRICK[2]);
}

function steamWorkshop(b) {
  stack(b, 60, 0, 30);
  b.rect(62, 3, 4, 23, BRICK[1]);
  b.rect(61, 8, 6, 1, BRICK[2]);
  wall(b, 18, 30, 48, 21, 1);
  pitchedRoof(b, 18, 68, 48, 15, 27);
  b.rect(20, 27, 47, 2, SLATE[2]);
  b.rect(20, 29, 47, 1, SLATE[0]);
  b.rect(21, 30, 44, 1, STONE[1]);

  wall(b, 3, 14, 20, 37, 1);
  pitchedRoof(b, 1, 25, 12, 4, 13);
  b.rect(3, 15, 20, 2, STONE[2]);
  b.rect(4, 36, 18, 2, STONE[1]);
  opening(b, 8, 20, 10, 35, true);
  windowPane(b, 8, 23, 10, 11);
  b.rect(8, 41, 10, 8, IRON[0]);
  b.rect(9, 42, 8, 6, OAK[0]);
  b.rect(10, 44, 6, 2, AMBER);
  b.px(12, 44, LAMP);

  b.rect(3, 50, 64, 2, STONE[1]);
  b.rect(4, 49, 62, 1, STONE[2]);
  opening(b, 25, 33, 17, 50, true);
  b.rect(23, 51, 22, 2, STONE[0]);
  b.rect(25, 51, 18, 1, STONE[2]);

  opening(b, 46, 32, 19, 50, true);
  b.ell(55, 40, 9, 9, IRON[2]);
  b.ell(55, 40, 7, 7, INSET);
  b.line(50, 35, 60, 45, IRON[1]);
  b.line(60, 35, 50, 45, IRON[1]);
  b.ell(55, 40, 2, 2, '#c17f51');
  b.px(54, 39, '#f2bb79');
  b.rect(46, 50, 20, 1, IRON[1]);
  b.rect(43, 36, 1, 13, BRICK[2]);
  b.rect(66, 36, 1, 13, BRICK[0]);
}

function patternShop(b) {
  wall(b, 3, 11, 33, 24, 1);
  b.rect(6, 16, 29, 19, INSET);
  b.rect(26, 16, 8, 19, '#46313a');
  b.rect(4, 16, 2, 19, STONE[2]);
  b.rect(34, 16, 2, 19, STONE[1]);
  b.line(5, 21, 10, 16, OAK[2]);
  b.line(29, 16, 34, 21, OAK[1]);
  pitchedRoof(b, 0, 38, 13, 3, 13);
  b.rect(2, 15, 35, 1, STONE[1]);
  b.rect(3, 34, 34, 2, STONE[0]);

  // Two matching forms on the open casting bench, not behind shop glazing.
  b.rect(8, 28, 16, 2, OAK[2]);
  b.rect(10, 30, 2, 5, OAK[1]);
  b.rect(21, 30, 2, 5, OAK[0]);
  for (var x = 9; x <= 17; x += 8) {
    b.rect(x, 24, 6, 4, '#e5b97c');
    b.rect(x + 2, 21, 3, 4, '#f7d596');
    b.rect(x + 4, 25, 2, 3, OAK[1]);
  }

  // The oversized timber casting pattern stands outside on a low trestle.
  b.line(40, 34, 45, 23, OAK[0], 2);
  b.line(49, 23, 53, 34, OAK[0], 2);
  b.rect(39, 31, 16, 2, OAK[1]);
  b.ell(47, 23, 7, 7, OAK[1]);
  b.rect(45, 14, 4, 18, OAK[1]);
  b.rect(38, 21, 18, 4, OAK[1]);
  b.rect(40, 16, 4, 4, OAK[1]);
  b.rect(50, 16, 4, 4, OAK[1]);
  b.rect(40, 26, 4, 4, OAK[1]);
  b.rect(50, 26, 4, 4, OAK[1]);
  b.ell(46, 22, 6, 6, '#e5b97c');
  b.rect(44, 14, 4, 16, '#e5b97c');
  b.rect(38, 20, 16, 4, '#e5b97c');
  b.rect(40, 16, 3, 4, '#e5b97c');
  b.rect(50, 16, 3, 4, '#e5b97c');
  b.rect(40, 25, 3, 4, '#e5b97c');
  b.rect(50, 25, 3, 4, '#e5b97c');
  b.rect(44, 14, 3, 1, '#f7d596');
  b.rect(38, 20, 3, 1, '#f7d596');
  b.rect(42, 19, 8, 1, OAK[2]);
  b.rect(43, 26, 7, 1, OAK[2]);
  b.ell(46, 22, 2, 2, OAK[0]);
}

function dispatchShed(b) {
  wall(b, 3, 17, 50, 16, 1);
  b.rect(1, 12, 54, 6, SLATE[1]);
  b.rect(2, 12, 51, 1, SLATE[2]);
  b.rect(0, 17, 56, 1, SLATE[0]);
  windowPane(b, 8, 21, 8, 7);
  windowPane(b, 43, 21, 7, 7);

  opening(b, 19, 17, 21, 33, false);
  b.rect(17, 16, 2, 17, OAK[0]);
  b.rect(40, 16, 2, 17, OAK[0]);
  b.rect(20, 11, 19, 7, OAK[1]);
  pitchedRoof(b, 15, 43, 29, 3, 13);
  b.rect(25, 14, 9, 3, OAK[2]);
  b.rect(29, 16, 1, 9, STONE[2]);
  b.rect(25, 25, 9, 7, OAK[1]);
  b.line(26, 31, 32, 26, OAK[2]);
  b.rect(3, 32, 50, 1, STONE[0]);
  b.rect(16, 33, 28, 1, STONE[1]);
}

function industrialSmithy(b) {
  b.rect(42, 2, 8, 24, BRICK[0]);
  b.rect(43, 3, 5, 23, BRICK[1]);
  b.rect(41, 0, 10, 3, IRON[0]);
  b.rect(42, 0, 8, 1, IRON[2]);
  b.rect(42, 11, 8, 1, BRICK[2]);
  wall(b, 4, 17, 43, 19, 1);
  opening(b, 7, 22, 34, 36, false);
  b.rect(27, 22, 19, 14, STONE[1]);
  b.rect(27, 22, 2, 13, STONE[2]);
  b.rect(30, 33, 16, 3, STONE[0]);
  b.ell(39, 29, 6, 5, INSET);
  b.rect(33, 29, 13, 4, INSET);
  b.rect(35, 30, 9, 2, '#bd543b');
  b.rect(37, 30, 4, 1, LAMP);
  b.rect(11, 34, 10, 2, OAK[0]);
  b.rect(14, 31, 5, 3, IRON[1]);
  b.rect(12, 28, 10, 3, IRON[2]);
  b.rect(9, 28, 4, 1, IRON[2]);
  b.rect(10, 29, 3, 1, IRON[1]);
  b.rect(12, 30, 10, 1, IRON[1]);
  b.rect(13, 33, 7, 1, IRON[2]);
  b.rect(4, 36, 44, 1, STONE[0]);
  pitchedRoof(b, 1, 52, 18, 8, 17);
  b.rect(2, 17, 49, 1, SLATE[2]);
}

function industrialGranary(b) {
  wall(b, 2, 11, 22, 24, 1);
  b.rect(2, 13, 2, 21, STONE[1]);
  b.rect(22, 13, 2, 21, STONE[0]);
  b.rect(5, 13, 16, 5, BRICK[0]);
  for (var x = 6; x <= 18; x += 6) {
    b.rect(x, 13, 3, 4, INSET);
    b.rect(x, 15, 3, 1, STONE[0]);
    b.rect(x, 17, 3, 1, STONE[2]);
  }
  opening(b, 6, 20, 14, 35, true);
  b.rect(6, 24, 6, 11, OAK[1]);
  b.rect(14, 24, 6, 11, OAK[1]);
  b.rect(7, 23, 5, 1, OAK[1]);
  b.rect(14, 23, 5, 1, OAK[1]);
  b.rect(8, 22, 10, 1, OAK[2]);
  b.line(7, 33, 11, 26, OAK[2]);
  b.line(14, 26, 18, 33, OAK[2]);
  b.rect(10, 30, 5, 1, IRON[1]);
  b.rect(2, 35, 22, 2, STONE[1]);
  b.rect(5, 36, 16, 1, STONE[2]);
  b.ell(3, 32, 2, 3, OAK[1]);
  b.ell(3, 32, 1, 2, '#e5b97c');
  b.px(3, 29, OAK[2]);
  b.ell(22, 32, 2, 3, OAK[1]);
  b.ell(22, 32, 1, 2, '#e5b97c');
  b.px(22, 29, OAK[2]);
  for (var i = 0; i < 26; i++) {
    var distance = Math.min(i, 25 - i);
    var top = distance < 5 ? 10 - distance : Math.max(2, 7 - Math.floor(distance / 2));
    b.rect(i, top, 1, 12 - top, SLATE[i < 13 ? 1 : 0]);
    b.px(i, top, SLATE[i < 13 ? 2 : 1]);
  }
  b.rect(0, 12, 26, 1, SLATE[0]);
  b.rect(1, 11, 24, 1, SLATE[2]);
}

function saveLayer(id, page) {
  SPR.layer(0).cel(0).image.putImageData(page.d);
  SPR.saveAs(DIR + 'game/assets/world/industrial/' + id + '.png');
}

function layer(draw, width, height, center, foot) {
  var piece = new Buf(width, height);
  var page = new Buf(384, 80);
  draw(piece);
  blit(page, outlined(piece, OUT), center - Math.floor(width / 2) - 1, foot - height - 1);
  return page;
}

var back = layer(steamWorkshop, 69, 53, 37, 66);
// Same pine and shadow as signature_landmarks.js.
var tree = new Buf(16, 26);
pine(tree);
back.ell(204, 65, 6, 1.5, '#5f8236');
blit(back, outlined(tree, OUT), 195, 38);
saveLayer('static_back', back);
SPR.saveAs(DIR + 'art/reference/signature_industrial.png');
saveLayer('pattern_shop', layer(patternShop, 56, 36, 100, 66));
saveLayer('dispatch_shed', layer(dispatchShed, 56, 34, 100, 66));
saveLayer('building_smithy', layer(industrialSmithy, 53, 37, 184, 79));
saveLayer('building_granary', layer(industrialGranary, 26, 37, 234, 67));

function plate(id, cx, draw) {
  saveLayer(id, layer(function (b) {
    b.rect(0, 7, 12, 1, OAK[2]);
    b.rect(1, 8, 10, 1, OAK[0]);
    draw(b);
  }, 12, 9, cx, 65));
}

function collars(b, x) {
  b.rect(x, 3, 5, 4, IRON[1]);
  b.rect(x, 3, 5, 1, IRON[2]);
  b.px(x + 2, 4, INSET);
}

plate('wood_master', 16, function (b) {
  b.rect(1, 5, 10, 2, OAK[2]);
  b.rect(4, 3, 5, 2, AMBER);
  b.rect(6, 1, 2, 4, LAMP);
});
plate('iron_collars', 16, function (b) { collars(b, 1); collars(b, 6); });
plate('turned_sample', 55, function (b) { collars(b, 4); });
plate('paired_parts', 55, function (b) { collars(b, 1); collars(b, 6); });
plate('shared_tools', 55, function (b) {
  b.rect(1, 1, 10, 2, OAK[1]);
  b.rect(2, 2, 2, 5, IRON[2]); b.rect(6, 3, 1, 4, AMBER); b.rect(9, 2, 2, 5, IRON[1]);
});
plate('sample_row', 55, function (b) {
  for (var i = 1; i <= 9; i += 4) {
    b.rect(i, 3, 2, 4, IRON[2]); b.px(i, 3, LAMP);
  }
});
plate('labelled_crate', 55, function (b) {
  b.rect(2, 1, 8, 6, OAK[1]); b.line(2, 6, 9, 1, OAK[2]); b.rect(5, 3, 3, 2, STONE[2]);
});
plate('lighting_plan', 55, function (b) {
  b.rect(0, 0, 12, 7, STONE[2]); b.rect(5, 0, 2, 7, STONE[0]);
  b.rect(1, 2, 3, 3, SLATE[2]); b.rect(8, 2, 3, 3, SLATE[2]);
  b.px(2, 3, AMBER); b.px(9, 3, AMBER);
});
