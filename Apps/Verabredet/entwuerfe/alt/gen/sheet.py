import sys
from PIL import Image
d='/tmp/claude-0/s/360255441233/scratchpad/pv/'
for m in sys.argv[1:]:
  W=Image.new('RGB',(390*5+40,844),'white')
  for i in range(5): W.paste(Image.open(f'{d}{m}-{i+1}.png'),(i*400,0))
  W.save(f'{d}{m}.png')
