// @open tools/art/dist/medieval_villagers_canvas.png
// @canvas 308x30
saveOutfitSheets(SPR, DIR + 'game/assets/world/communications/villagers/',
  ['collared_shirt', 'town_coat'], [
    palWith(PAL.clothMira, { shirt: '#528983', shirtD: '#345b61', trim: '#dfba7f', pants: '#a08a72' }),
    palWith(PAL.clothTheo, { shirt: '#a76049', shirtD: '#72433d', trim: '#e3b779', pants: '#998777' }),
    palWith(PAL.clothWren, { shirt: '#767a96', shirtD: '#4f526e', trim: '#cdd5ba', pants: '#98816d' })
  ], false);
