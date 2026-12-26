// @open tools/art/dist/medieval_villagers_canvas.png
// @canvas 308x30
saveOutfitSheets(SPR, DIR + 'game/assets/world/computing/villagers/',
  ['bench_jacket', 'checker_apron'], [
    palWith(PAL.clothMira, { shirt: '#577b86', shirtD: '#384b5f', coat: '#cf9751',
      coatD: '#875134', trim: '#f5deb0' }),
    palWith(PAL.clothTheo, { shirt: '#668094', shirtD: '#394c69', coat: '#dda65d',
      coatD: '#8d6239', trim: '#f6e5b5' }),
    palWith(PAL.clothWren, { shirt: '#678b85', shirtD: '#3c5758', coat: '#c98646',
      coatD: '#7a4837', trim: '#f3d398' })
  ], false);
