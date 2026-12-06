// @open tools/art/dist/electrical_buildings_canvas.png
// @canvas 384x80

var BRICK = ['#774843', '#a16955', '#c58766'];
var INK = ['#252e40', '#3b5069', '#63798b'];
var TRIM = ['#a88c72', '#cfb48d', '#efdbac'];
var COPPER = ['#75423e', '#ab6451', '#d59265'];
var GLASS = ['#394e63', '#628a94', '#a9c3b9'];
var DARK = '#2b2635';
var LAMP = '#ffd087';

function bricks(b, x, y, w, h) {
  b.rect(x, y, w, h, BRICK[1]);
  b.rect(x, y, 2, h, BRICK[2]);
  b.rect(x + w - 3, y, 3, h, BRICK[0]);
  for (var r = 3; r < h; r += 4) {
    for (var i = 4 + r % 8; i < w - 5; i += 9) b.rect(x + i, y + r, 4, 1, BRICK[0]);
  }
}

function roof(b, x, y, w, rise, hip) {
  for (var i = 0; i < w; i++) {
    var edge = Math.min(i, w - 1 - i, hip);
    var drop = Math.floor(rise * (hip - edge) / hip);
    b.rect(x + i, y + drop, 1, rise + 3 - drop, INK[i >= w - hip ? 0 : 1]);
    b.px(x + i, y + drop, INK[i >= w - hip ? 1 : 2]);
    if (i % 8 < 3 && drop + 3 <= rise) b.px(x + i, y + drop + 3, INK[0]);
  }
  b.rect(x, y + rise + 2, w, 1, INK[0]);
}

function windowBay(b, x, y, w, h) {
  b.rect(x, y, w, h, DARK);
  b.rect(x + 1, y + 1, w - 2, h - 2, GLASS[0]);
  b.rect(x + 1, y + 1, w - 2, 2, GLASS[1]);
  for (var i = 4; i < w - 1; i += 5) b.rect(x + i, y + 1, 1, h - 1, TRIM[1]);
  b.rect(x - 1, y + h, w + 2, 1, TRIM[2]);
}

function lightHouse(b) {
  // The left monitor rises above the dynamo; the lower right wing is for people.
  bricks(b, 3, 20, 47, 31);
  roof(b, 1, 12, 51, 8, 15);
  b.rect(10, 5, 28, 10, INK[0]);
  windowBay(b, 11, 6, 26, 7);
  roof(b, 7, 1, 34, 4, 6);
  bricks(b, 47, 30, 23, 21);
  roof(b, 45, 23, 27, 8, 10);
  b.rect(3, 23, 44, 2, TRIM[2]);
  b.rect(49, 33, 20, 1, TRIM[1]);
  windowBay(b, 49, 35, 18, 15);

  b.rect(6, 29, 19, 20, TRIM[1]);
  b.rect(7, 30, 17, 18, DARK);
  b.ell(15, 38, 6, 5, COPPER[0]);
  b.ell(13, 37, 5, 4, COPPER[1]);
  for (var x = 10; x <= 17; x += 2) b.rect(x, 34, 1, 7, COPPER[2]);
  b.rect(8, 40, 15, 2, INK[2]);
  b.rect(8, 43, 14, 5, '#554048');
  b.rect(6, 48, 19, 1, TRIM[2]);

  b.ell(34, 37, 10, 9, TRIM[2]);
  b.rect(24, 37, 22, 14, TRIM[1]);
  b.ell(34, 37, 7, 7, DARK);
  b.rect(27, 37, 15, 14, DARK);
  b.rect(3, 51, 67, 1, TRIM[0]);
  b.rect(24, 51, 22, 1, TRIM[2]);
}

function lampWorks(b) {
  bricks(b, 3, 18, 48, 18);
  b.rect(8, 19, 40, 16, DARK);
  for (var bay = 0; bay < 3; bay++) {
    var start = 1 + bay * 17;
    for (var i = 0; i < 17; i++) {
      var edge = 6 + Math.floor(i * 0.56);
      b.rect(start + i, edge, 1, 12 - Math.floor(i * 0.56), INK[1]);
      b.px(start + i, edge, INK[2]);
    }
    b.rect(start + 1, 8, 2, 6, GLASS[2]);
  }
  b.rect(1, 17, 51, 2, INK[0]);
  b.rect(5, 19, 2, 17, TRIM[2]);
  b.rect(48, 19, 2, 17, TRIM[1]);
  b.rect(12, 29, 30, 2, TRIM[1]);
  for (var x = 15; x < 45; x += 9) {
    b.ell(x, 25, 2.5, 3, GLASS[2]);
    b.px(x - 1, 24, '#e9e1b8');
    b.rect(x - 1, 28, 3, 1, COPPER[2]);
  }
  b.rect(14, 31, 2, 5, BRICK[2]);
  b.rect(38, 31, 2, 5, BRICK[0]);
  b.rect(4, 36, 46, 1, TRIM[0]);
}

function readingRoom(b) {
  bricks(b, 4, 16, 48, 24);
  roof(b, 0, 4, 55, 12, 15);
  b.rect(5, 19, 47, 2, TRIM[1]);
  b.rect(8, 22, 11, 18, TRIM[2]);
  b.rect(9, 23, 8, 17, DARK);
  bricks(b, 22, 22, 29, 18);
  b.rect(21, 21, 32, 2, INK[1]);
  windowBay(b, 23, 24, 27, 12);
  b.rect(25, 32, 23, 2, TRIM[1]);
  b.rect(33, 31, 4, 1, TRIM[2]);
  b.rect(4, 40, 49, 1, TRIM[0]);
}

function tradingPost(b) {
  b.rect(7, 18, 42, 17, BRICK[1]);
  b.rect(12, 18, 34, 17, DARK);
  b.rect(8, 19, 3, 16, TRIM[2]);
  b.rect(46, 18, 3, 18, TRIM[1]);
  b.rect(14, 29, 16, 3, TRIM[2]);
  b.rect(15, 32, 14, 3, TRIM[0]);
  b.rect(34, 29, 8, 6, COPPER[1]);
  b.rect(36, 24, 6, 6, COPPER[2]);
  b.line(11, 24, 17, 18, TRIM[1]);
  b.line(46, 24, 40, 18, TRIM[1]);
  b.rect(1, 13, 51, 3, INK[2]);
  b.rect(0, 15, 55, 3, INK[1]);
  b.rect(1, 17, 54, 1, INK[0]);
  for (var x = 4; x < 49; x += 7) b.rect(x, 15, 4, 1, INK[2]);
  b.rect(5, 35, 46, 3, TRIM[0]);
  b.rect(5, 35, 46, 1, TRIM[2]);
  b.rect(29, 38, 14, 1, TRIM[1]);
  b.rect(31, 39, 11, 1, TRIM[2]);
}

function pottersYard(b) {
  bricks(b, 22, 24, 32, 15);
  b.rect(25, 24, 25, 15, DARK);
  roof(b, 20, 17, 35, 6, 6);
  b.rect(24, 34, 26, 2, TRIM[1]);
  for (var x = 31; x < 50; x += 7) {
    b.ell(x, 31, 2.5, 2.5, COPPER[2]);
    b.rect(x - 1, 28, 3, 1, TRIM[2]);
  }
  b.ell(14, 28, 13, 11, BRICK[0]);
  b.ell(12, 27, 11, 11, BRICK[1]);
  b.ell(13, 20, 8, 13, BRICK[1]);
  b.ell(10, 24, 5, 13, BRICK[2]);
  b.rect(10, 3, 8, 13, BRICK[1]);
  b.rect(9, 2, 10, 3, BRICK[0]);
  b.rect(9, 2, 9, 1, BRICK[2]);
  b.rect(6, 22, 16, 1, BRICK[0]);
  b.rect(3, 28, 21, 1, TRIM[1]);
  b.ell(13, 35, 5, 4, DARK);
  b.rect(9, 35, 9, 3, DARK);
  b.rect(11, 36, 5, 2, '#ac553f');
  b.px(12, 36, '#e69e59');
  b.rect(4, 39, 21, 1, TRIM[0]);
}

function save(id, page) {
  SPR.layer(0).cel(0).image.putImageData(page.d);
  SPR.saveAs(DIR + 'game/assets/world/electrical/' + id + '.png');
}

function layer(draw, w, h, x, y) {
  var piece = new Buf(w, h), page = new Buf(384, 80);
  draw(piece);
  blit(page, outlined(piece, OUT), x - 1, y - 1);
  return page;
}

var back = layer(lightHouse, 72, 52, 0, 14);
var tree = new Buf(16, 26);
pine(tree);
back.ell(204, 65, 6, 1.5, '#5f8236');
blit(back, outlined(tree, OUT), 195, 38);
save('static_back', back);
SPR.saveAs(DIR + 'art/reference/signature_electrical.png');
save('lamp_works', layer(lampWorks, 54, 37, 74, 29));
save('public_reading_room', layer(readingRoom, 55, 41, 73, 25));
save('building_trading_post', layer(tradingPost, 55, 40, 81, 39));
save('potters_yard', layer(pottersYard, 56, 40, 72, 39));

function light(id, draw) {
  var page = new Buf(384, 80);
  draw(page);
  save(id + '_glow', page);
}

function glow(b, x, y) {
  lightRect(b, x - 3, y, 7, 2, '#eb8c3a', 65);
  lightRect(b, x - 2, y - 1, 5, 3, '#ffa43d', 132);
  lightRect(b, x - 1, y, 3, 1, '#ffd97d', 220);
  lightRect(b, x, y, 1, 1, '#ffe9a4', 250);
}

function lightRect(b, x, y, w, h, color, alpha) {
  b.rect(x, y, w, h, color);
  for (var row = y; row < y + h; row++) {
    for (var col = x; col < x + w; col++) b.d[(row * b.w + col) * 4 + 3] = alpha;
  }
}

function openingDisplay(id, isReading) {
  var lampX = isReading ? 53 : 62;
  save(id, layer(function (b) {
    b.rect(0, 12, 15, 2, TRIM[1]);
    if (isReading) {
      b.rect(7, 10, 6, 2, TRIM[2]);
      b.px(10, 10, COPPER[1]);
      b.rect(3, 5, 1, 7, COPPER[2]);
    } else {
      b.rect(2, 9, 5, 3, INK[2]);
      b.rect(1, 8, 7, 1, COPPER[2]);
      b.rect(12, 0, 1, 4, INK[0]);
    }
    var x = isReading ? 3 : 12;
    b.rect(x - 2, 3, 5, 2, COPPER[1]);
    b.px(x, 5, LAMP);
  }, 15, 14, 50, 47));
  light(id, function (b) { glow(b, lampX, 52); });
}

openingDisplay('reading_lamp', true);
openingDisplay('workbench_lamp', false);
save('remote_lamp', layer(function (b) {
  b.rect(2, 0, 1, 2, COPPER[1]);
  b.rect(0, 2, 5, 2, INK[2]);
  b.rect(1, 4, 3, 1, LAMP);
}, 5, 5, 8, 47));
light('remote_lamp', function (b) { glow(b, 10, 51); });
light('public_reading_room', function (b) {
  for (var x = 98; x <= 118; x += 5) {
    lightRect(b, x, 51, 3, 5, '#ff9b44', 125);
    lightRect(b, x, 52, 2, 2, '#ffd084', 190);
  }
});

function fitting(b, x) {
  b.ell(x + 2, 3, 2, 2, GLASS[2]);
  b.px(x + 1, 2, TRIM[2]);
  b.rect(x + 1, 5, 3, 2, COPPER[2]);
}

function proof(id, draw) {
  save(id, layer(function (b) {
    b.rect(0, 7, 14, 1, TRIM[2]);
    b.rect(1, 8, 12, 1, TRIM[0]);
    draw(b);
  }, 14, 9, 7, 56));
}

proof('tested_fitting', function (b) { fitting(b, 4); });
proof('matched_fittings', function (b) { fitting(b, 1); fitting(b, 8); });
proof('shared_room_model', function (b) {
  b.rect(1, 3, 12, 2, TRIM[0]); b.rect(2, 5, 2, 2, BRICK[2]);
  b.rect(10, 5, 2, 2, BRICK[2]); b.rect(3, 2, 4, 1, TRIM[2]);
});
proof('paired_room_lamps', function (b) {
  b.rect(1, 2, 12, 1, COPPER[2]); b.rect(6, 1, 2, 6, INK[2]);
  b.rect(1, 4, 3, 2, LAMP); b.rect(10, 4, 3, 2, LAMP);
});
proof('reading_room_model', function (b) {
  b.rect(2, 3, 10, 4, GLASS[2]); b.rect(1, 2, 12, 1, INK[2]);
  b.rect(4, 3, 1, 4, TRIM[1]); b.rect(9, 3, 1, 4, TRIM[1]);
});
proof('two_end_plan', function (b) {
  b.rect(2, 1, 10, 6, TRIM[2]); b.line(3, 5, 10, 3, INK[1]);
  b.rect(2, 4, 2, 2, COPPER[1]); b.rect(10, 2, 2, 2, COPPER[1]);
});
