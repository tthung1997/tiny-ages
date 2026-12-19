// @open tools/art/dist/medieval_villagers_canvas.png
// @canvas 308x30
saveOutfitSheets(SPR, DIR + 'game/assets/world/information/villagers/',
  ['cardigan', 'archive_coat'], [
    palWith(PAL.clothMira, { shirt: '#bc5b4b', shirtD: '#863f43', coat: '#3b6771',
      coatD: '#253e4a', trim: '#fff1cb', pants: '#a08a72' }),
    palWith(PAL.clothTheo, { shirt: '#ba754e', shirtD: '#865343', coat: '#466c80',
      coatD: '#2c465c', trim: '#fff1cb', pants: '#998777' }),
    palWith(PAL.clothWren, { shirt: '#a75d55', shirtD: '#77444e', coat: '#527483',
      coatD: '#35465b', trim: '#fff1cb', pants: '#98816d' })
  ], false);
