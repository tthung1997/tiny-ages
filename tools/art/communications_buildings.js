// @open tools/art/dist/communications_buildings_canvas.png
// @canvas 384x80

var TILE = ['#263944', '#38606a', '#66918b'];
var BRICK = ['#70453e', '#a66250', '#cc8a65'];
var STONE = ['#a5886d', '#c7b08b', '#ecd7a4'];
var BRASS = ['#8b5f39', '#ba8647', '#f1c878'];
var GLASS = ['#384758', '#587f85', '#a2bbb0'];
var WOOD = ['#624237', '#986442', '#d29c61'];
var PORCELAIN = ['#96896e', '#d8ceb0', '#fff1cb'];
var DARK = '#2b2635';
var SIGNAL = '#fac96b';

function wall(b, x, y, w, h) {
  b.rect(x, y, w, h, BRICK[1]);
  b.rect(x, y, 2, h, BRICK[2]);
  b.rect(x + w - 3, y, 3, h, BRICK[0]);
  for (var row = 5; row < h - 2; row += 5) {
    for (var i = 4 + row % 6; i < w - 6; i += 10) b.rect(x + i, y + row, 4, 1, BRICK[0]);
  }
}

function roof(b, x, y, w, h, left, right) {
  for (var i = 0; i < w; i++) {
    var drop = Math.max(0, h - Math.floor(i * h / left), h - Math.floor((w - i - 1) * h / right));
    b.rect(x + i, y + drop, 1, h - drop + 3, TILE[i >= w - right ? 0 : 1]);
    b.px(x + i, y + drop, TILE[i >= w - right ? 1 : 2]);
  }
  b.rect(x, y + h + 2, w, 1, TILE[0]);
}

function arch(b, x, y, w, h, interior) {
  b.ell(x + (w - 1) / 2, y + 6, w / 2, 6, STONE[2]);
  b.rect(x, y + 6, w, h - 6, STONE[1]);
  b.ell(x + (w - 1) / 2, y + 7, (w - 4) / 2, 5, interior);
  b.rect(x + 2, y + 7, w - 4, h - 7, interior);
}

function windowBay(b, x, y, w, h) {
  b.rect(x, y, w, h, DARK);
  b.rect(x + 1, y + 1, w - 2, h - 2, GLASS[0]);
  b.rect(x + 1, y + 1, w - 2, 2, GLASS[1]);
  for (var i = 4; i < w - 1; i += 5) b.rect(x + i, y + 1, 1, h - 2, GLASS[2]);
  b.rect(x - 1, y + h, w + 2, 1, STONE[2]);
}

function insulator(b, x, y) {
  b.rect(x, y, 2, 6, TILE[0]);
  b.rect(x - 1, y + 1, 4, 2, PORCELAIN[1]);
  b.rect(x - 1, y + 1, 3, 1, PORCELAIN[2]);
  b.rect(x - 1, y + 4, 4, 1, PORCELAIN[0]);
}

function signalHouse(b) {
  wall(b, 2, 27, 29, 24);
  roof(b, 1, 17, 30, 9, 8, 9);
  b.rect(4, 30, 20, 18, STONE[1]);
  b.rect(6, 32, 16, 14, DARK);
  b.rect(7, 42, 14, 2, WOOD[2]);
  b.rect(9, 44, 2, 2, WOOD[0]); b.rect(18, 44, 2, 2, WOOD[0]);
  b.ell(13, 37, 5, 4, BRASS[0]); b.ell(12, 36, 4, 3, BRASS[2]);
  b.ell(13, 37, 2.5, 2.5, PORCELAIN[2]); b.line(13, 37, 14, 35, DARK);
  b.rect(18, 37, 2, 5, TILE[2]);

  wall(b, 25, 17, 22, 34);
  roof(b, 22, 9, 29, 9, 12, 10);
  b.rect(9, 11, 21, 8, TILE[0]);
  windowBay(b, 11, 12, 17, 5);
  roof(b, 6, 6, 25, 4, 4, 6);
  b.rect(30, 4, 2, 10, TILE[0]); b.rect(39, 4, 2, 10, TILE[0]);
  b.line(30, 11, 35, 5, TILE[0]); b.px(30, 7, TILE[2]); b.px(39, 8, TILE[2]);
  b.rect(24, 4, 21, 2, WOOD[1]);
  insulator(b, 25, 0); insulator(b, 42, 0);
  b.line(26, 5, 20, 23, TILE[0]); b.line(20, 23, 20, 36, TILE[0]);
  b.line(21, 23, 21, 34, BRASS[1]); b.line(44, 5, 54, 19, BRASS[0]);
  b.rect(27, 21, 19, 1, STONE[2]);
  windowBay(b, 30, 23, 12, 6);
  arch(b, 31, 31, 15, 20, DARK);
  b.rect(29, 41, 2, 10, STONE[2]);
  b.rect(34, 50, 9, 1, '#483a40');

  wall(b, 47, 28, 24, 23);
  roof(b, 45, 17, 27, 10, 6, 8);
  b.rect(48, 30, 20, 18, WOOD[0]);
  b.rect(49, 31, 18, 16, DARK);
  b.rect(50, 32, 16, 3, GLASS[1]); b.rect(54, 32, 1, 3, STONE[2]);
  b.rect(61, 32, 1, 3, STONE[1]);
  b.rect(49, 42, 19, 2, WOOD[2]);
  b.rect(52, 38, 7, 4, WOOD[1]); b.rect(53, 38, 6, 2, PORCELAIN[2]);
  b.rect(61, 39, 4, 3, TILE[2]); b.rect(62, 38, 2, 1, BRASS[2]);
  b.rect(48, 46, 20, 2, STONE[1]);
  b.rect(4, 51, 66, 1, STONE[0]);
  b.rect(5, 50, 17, 1, STONE[2]); b.rect(49, 50, 19, 1, STONE[2]);
  b.rect(31, 51, 15, 1, STONE[2]);
}

function signalBench(b) {
  // Leave air between the two stations so the cable, not a roof, joins them.
  b.rect(8, 4, 4, 29, WOOD[1]); b.rect(8, 5, 1, 27, WOOD[2]);
  b.rect(42, 9, 4, 24, WOOD[1]); b.rect(42, 10, 1, 22, WOOD[2]);
  b.rect(5, 12, 16, 2, WOOD[1]); b.line(9, 18, 15, 13, WOOD[2]);
  b.rect(35, 16, 14, 2, WOOD[1]); b.line(44, 22, 38, 17, WOOD[2]);
  b.rect(7, 5, 10, 2, TILE[1]); b.rect(37, 10, 11, 2, TILE[1]);
  insulator(b, 14, 3); insulator(b, 37, 8);
  b.line(15, 7, 22, 12, DARK, 2); b.line(22, 12, 29, 14, DARK, 2);
  b.line(29, 14, 38, 12, DARK, 2);
  b.line(16, 7, 22, 11, BRASS[2]); b.line(22, 11, 29, 13, BRASS[2]);
  b.line(29, 13, 37, 11, BRASS[2]);
  b.rect(17, 9, 1, 7, BRASS[0]); b.rect(36, 13, 1, 7, BRASS[0]);

  b.rect(14, 14, 2, 4, BRASS[1]);
  b.ell(15, 19, 5.5, 4.5, BRASS[0]); b.ell(14, 18, 4, 3, BRASS[2]);
  b.rect(9, 21, 13, 2, BRASS[1]); b.rect(9, 21, 11, 1, BRASS[2]);
  b.rect(14, 23, 3, 2, BRASS[0]); b.px(15, 24, BRASS[2]);

  b.rect(33, 20, 13, 8, TILE[0]);
  b.ell(39, 22, 6.5, 6, BRASS[0]); b.ell(39, 22, 5, 4.5, PORCELAIN[2]);
  b.line(39, 23, 42, 20, '#a54f3a'); b.px(36, 20, PORCELAIN[0]);
  b.px(39, 19, PORCELAIN[0]); b.px(39, 23, TILE[0]);
  b.rect(37, 26, 5, 2, TILE[1]);

  b.rect(5, 29, 16, 3, WOOD[2]); b.rect(32, 29, 17, 3, WOOD[2]);
  b.rect(6, 31, 14, 1, WOOD[0]); b.rect(33, 31, 15, 1, WOOD[0]);
  b.rect(7, 32, 3, 3, WOOD[1]); b.rect(17, 32, 3, 3, WOOD[1]);
  b.rect(33, 32, 3, 3, WOOD[1]); b.rect(45, 32, 3, 3, WOOD[1]);
  b.rect(4, 35, 46, 1, STONE[1]);
  b.rect(21, 34, 10, 1, STONE[2]);
}

function visitorsRoom(b) {
  wall(b, 3, 16, 47, 19);
  b.rect(2, 13, 49, 5, STONE[0]); b.rect(2, 13, 49, 1, STONE[2]);
  b.rect(3, 15, 47, 1, BRICK[0]);
  roof(b, 3, 12, 17, 3, 5, 5);
  arch(b, 5, 17, 15, 18, DARK);
  b.rect(7, 32, 11, 1, WOOD[1]);
  b.rect(22, 19, 26, 14, STONE[2]); b.rect(23, 20, 24, 12, DARK);
  b.rect(24, 21, 22, 2, GLASS[1]); b.rect(34, 20, 2, 12, STONE[1]);
  b.rect(24, 29, 10, 2, WOOD[2]); b.rect(37, 29, 10, 2, WOOD[2]);
  b.ell(27, 26, 3, 2, BRASS[2]); b.ell(43, 26, 3, 2, BRASS[2]);
  b.px(26, 26, BRASS[0]); b.px(44, 26, BRASS[0]);
  b.rect(27, 27, 2, 2, TILE[2]); b.rect(42, 27, 2, 2, TILE[2]);
  b.rect(8, 9, 5, 6, STONE[1]); b.rect(40, 9, 6, 6, STONE[1]);
  insulator(b, 10, 5); insulator(b, 42, 5);
  b.line(11, 8, 26, 11, BRASS[0]); b.line(26, 11, 43, 8, BRASS[0]);
  b.rect(23, 11, 8, 1, BRASS[2]);
  b.rect(5, 34, 16, 1, STONE[2]);
  b.rect(4, 35, 45, 1, STONE[1]);
}

function fittingsShop(b) {
  wall(b, 3, 15, 31, 19);
  b.rect(6, 16, 25, 18, DARK);
  roof(b, 0, 3, 36, 12, 14, 9);
  b.rect(5, 17, 2, 16, STONE[2]); b.rect(31, 17, 3, 17, STONE[1]);
  b.line(6, 23, 11, 18, WOOD[1]); b.line(27, 18, 32, 23, WOOD[2]);

  b.rect(9, 28, 20, 2, WOOD[2]);
  b.rect(10, 30, 3, 4, WOOD[1]); b.rect(25, 30, 3, 4, WOOD[0]);
  b.rect(10, 25, 8, 3, TILE[1]); b.rect(12, 22, 5, 3, TILE[2]);
  b.rect(11, 22, 7, 1, PORCELAIN[1]); b.rect(14, 24, 1, 4, TILE[0]);
  b.ell(25, 24, 3.5, 3.5, BRASS[1]); b.ell(24, 24, 1.5, 1.5, DARK);
  b.px(23, 22, BRASS[2]);

  b.rect(34, 19, 17, 15, WOOD[0]);
  b.rect(36, 18, 14, 14, DARK);
  for (var x = 33; x < 53; x++) {
    var drop = Math.floor((x - 33) / 4);
    b.rect(x, 14 + drop, 1, 3, TILE[1]); b.px(x, 14 + drop, TILE[2]);
    b.px(x, 16 + drop, TILE[0]);
  }
  b.rect(49, 20, 2, 14, WOOD[1]); b.line(45, 20, 49, 23, WOOD[2]);
  b.rect(35, 24, 15, 1, WOOD[2]); b.rect(35, 31, 15, 2, WOOD[2]);
  for (var i = 38; i <= 46; i += 6) {
    b.rect(i, 18, 2, 6, PORCELAIN[0]); b.rect(i - 1, 20, 4, 2, PORCELAIN[2]);
    b.rect(i, 26, 2, 5, PORCELAIN[1]); b.rect(i - 1, 29, 4, 1, PORCELAIN[2]);
  }
  b.rect(3, 34, 48, 1, STONE[0]);
  b.rect(7, 33, 25, 1, STONE[2]);
}

function copyDispatch(b) {
  wall(b, 3, 9, 20, 25);
  b.rect(2, 6, 23, 3, STONE[1]); b.rect(2, 6, 23, 1, STONE[2]);
  b.rect(4, 2, 18, 4, TILE[0]); b.rect(4, 2, 18, 1, TILE[2]);
  windowBay(b, 7, 11, 12, 7);
  b.rect(6, 21, 14, 12, DARK);
  b.rect(7, 26, 12, 2, WOOD[2]); b.rect(8, 28, 2, 5, WOOD[1]);
  b.rect(8, 24, 5, 2, PORCELAIN[1]); b.rect(13, 24, 5, 2, PORCELAIN[2]);

  b.rect(22, 18, 28, 15, WOOD[0]);
  b.rect(23, 20, 24, 12, DARK);
  for (var x = 20; x < 52; x++) {
    var pale = Math.floor((x - 20) / 4) % 2 == 0;
    b.rect(x, 16, 1, 5, pale ? STONE[2] : BRICK[0]);
    b.px(x, 17, pale ? PORCELAIN[2] : BRICK[2]);
    b.px(x, 20, pale ? STONE[1] : '#673f3c');
  }
  b.rect(21, 21, 2, 13, WOOD[1]); b.rect(48, 21, 2, 13, WOOD[1]);
  b.rect(25, 23, 19, 6, WOOD[2]);
  for (var i = 26; i <= 38; i += 6) {
    b.rect(i, 24, 5, 4, DARK);
    b.rect(i, 25, 4, 3, PORCELAIN[2]);
    b.line(i, 25, i + 2, 26, WOOD[1]); b.px(i + 3, 25, WOOD[1]);
  }
  b.rect(23, 29, 25, 2, WOOD[2]);
  b.ell(30, 32, 4.5, 2, STONE[0]); b.ell(29, 31, 3, 2, STONE[2]);
  b.rect(28, 28, 4, 1, BRICK[1]); b.px(29, 30, PORCELAIN[2]);
  b.ell(42, 32, 5, 2, STONE[0]); b.ell(41, 31, 3.5, 2, STONE[1]);
  b.rect(40, 28, 4, 1, BRICK[1]); b.px(41, 30, PORCELAIN[2]);
  b.rect(3, 34, 47, 1, STONE[1]);
}

function layer(draw, w, h, x, y) {
  var piece = new Buf(w, h), page = new Buf(384, 80);
  draw(piece);
  blit(page, outlined(piece, OUT), x - 1, y - 1);
  return page;
}

function save(id, page) {
  SPR.layer(0).cel(0).image.putImageData(page.d);
  SPR.saveAs(DIR + 'game/assets/world/communications/' + id + '.png');
}

var back = layer(signalHouse, 72, 52, 0, 14);
var tree = new Buf(16, 26);
pine(tree);
back.ell(204, 65, 6, 1.5, '#5f8236');
blit(back, outlined(tree, OUT), 195, 38);
save('static_back', back);
save('signal_bench', layer(signalBench, 53, 36, 74, 30));
save('visitors_line_room', layer(visitorsRoom, 53, 36, 74, 30));
save('pattern_shop', layer(fittingsShop, 53, 35, 74, 31));
save('dispatch_shed', layer(copyDispatch, 53, 35, 74, 31));

function instrument(id, bell) {
  save(id, layer(function (b) {
    b.rect(0, 1, 8, 7, STONE[1]);
    if (bell) {
      b.ell(2, 4, 2, 2, BRASS[0]); b.rect(0, 5, 5, 1, BRASS[2]);
      b.px(1, 3, PORCELAIN[2]);
      b.rect(5, 0, 1, 6, WOOD[0]); b.rect(5, 0, 3, 2, '#e78c56');
    } else {
      b.line(1, 2, 1, 6, TILE[0]); b.line(1, 6, 4, 6, TILE[0]);
      b.rect(2, 3, 3, 2, BRASS[0]); b.ell(6, 3, 2, 2.5, BRASS[2]);
      b.px(6, 3, DARK); b.px(7, 2, PORCELAIN[2]);
    }
    b.rect(1, 7, 6, 1, WOOD[0]);
    b.px(6, 5, bell ? SIGNAL : GLASS[2]);
  }, 8, 8, 22, 48));
  var glow = new Buf(384, 80);
  glow.rect(27, 53, 3, 1, bell ? BRASS[0] : GLASS[1]);
  glow.px(28, 53, bell ? SIGNAL : GLASS[2]);
  var alpha = (53 * 384 + 27) * 4 + 3;
  glow.d[alpha] = 125;
  glow.d[alpha + 4] = 220;
  glow.d[alpha + 8] = 125;
  save(id + '_glow', glow);
}
instrument('call_bell_plate', true);
instrument('speaking_line_plate', false);

var roomGlow = new Buf(384, 80);
for (var x = 98; x <= 118; x += 16) {
  roomGlow.rect(x, 55, 5, 4, '#b86836');
  roomGlow.rect(x + 1, 56, 3, 2, '#ffd08a');
  for (var y = 55; y < 59; y++) {
    for (var dx = 0; dx < 5; dx++) {
      roomGlow.d[(y * 384 + x + dx) * 4 + 3] = y == 56 && dx > 0 && dx < 4 ? 145 : 84;
    }
  }
}
save('visitors_line_room_glow', roomGlow);

function proof(id, draw) {
  save(id, layer(function (b) {
    b.rect(0, 7, 14, 1, STONE[2]);
    b.rect(1, 8, 12, 1, STONE[0]);
    draw(b);
  }, 14, 9, 7, 56));
}

function card(b, x, y, mark) {
  b.rect(x, y, 5, 5, STONE[2]);
  b.rect(x + 1, y + 1, 3, 1, mark);
  b.rect(x + 1, y + 3, 2, 1, STONE[0]);
}

proof('reply_card', function (b) { card(b, 4, 2, TILE[1]); });
proof('acknowledgement_cards', function (b) {
  card(b, 1, 1, TILE[1]); card(b, 8, 2, BRASS[1]);
});
proof('named_ends', function (b) {
  b.rect(1, 2, 12, 4, TILE[1]);
  b.rect(3, 3, 3, 2, STONE[2]); b.rect(8, 3, 3, 2, STONE[2]);
});
proof('corrected_entry', function (b) {
  b.rect(2, 0, 10, 7, STONE[2]); b.line(3, 3, 10, 2, BRICK[1]);
  b.rect(4, 5, 6, 1, TILE[1]);
});
proof('practice_line_model', function (b) {
  b.line(3, 2, 10, 4, BRASS[2]);
  b.rect(1, 1, 3, 6, TILE[1]); b.rect(10, 2, 3, 5, TILE[1]);
  b.px(2, 2, SIGNAL); b.px(11, 3, SIGNAL);
});
proof('shared_record', function (b) {
  b.rect(1, 1, 12, 6, TILE[1]);
  card(b, 2, 1, BRICK[1]); card(b, 7, 1, BRICK[1]);
});
