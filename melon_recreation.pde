boolean[][] history = new boolean[4][]; // hold information about the last 4 frames
PImage renderFrame; //the actual rendering image
PImage inspoImage; //what image are we drawing from
import com.hamoid.processing.videoExport.VideoExport;
VideoExport videoExport;

int outsideBuffer = 3;

PVector blockSize = new PVector(25, 30);
int simWidth;
int simHeight;


void setup() {
  size(260, 155);
    pixelDensity(2);
  frameRate(60);

  simWidth = width+2*outsideBuffer;
  simHeight= height+2*outsideBuffer;
  initFlow();
  
  //random noise for the inspo image (could be done with an actual image too!)
  inspoImage = createImage(simWidth, simHeight, RGB);
  inspoImage.loadPixels();
  for (int x = 0; x < simWidth; x++) {
    color c = random(1) < 0.5 ? color(255) : color(0);
    for (int y = 0; y < simHeight; y++) inspoImage.pixels[x + y * simWidth] = c;
  }
  inspoImage.updatePixels();

  //what we actually render
  renderFrame = new PImage(width, height);

  //history[0] is the most recent thing of history
  history[0] = new boolean[simWidth*simHeight];

  //exporting for mp4
  videoExport = new VideoExport(this, "hello-video.mp4");
  videoExport.startMovie();
}

void draw() {
  background(0);
  renderFrame.loadPixels();
  //shift history by one
  history[3]=history[2];
  history[2]=history[1];
  history[1]=history[0];
  history[0] = new boolean[simWidth*simHeight];
  editFlow();
  
  //add a bunch of pixels from inspo to history [0]
  for (int x = 0; x < simWidth; x++) {
    for (int y = 0; y < simHeight; y++) {
      boolean inBorder = x < outsideBuffer || x >= simWidth - outsideBuffer
        || y < outsideBuffer || y >= simHeight - outsideBuffer;
      if (!inBorder) continue;
      int ix = (x+frameCount) % inspoImage.width;
      int iy = y % inspoImage.height;
      history[0][simIndex(x, y)] = brightness(inspoImage.pixels[ix + iy * inspoImage.width]) > (200+frameCount)%255;
    }
  }

  //cycle through blocks
  PVector randomShift = new PVector(random(blockSize.x), random(blockSize.y));
  for (int x=0; x<simWidth; x++) {
    for (int y=0; y<simHeight; y++) {
      //apply the ~flow~
      PVector flow = GetFloww(x+randomShift.x, y+randomShift.y);
      int newX = round(x + flow.x);
      int newY = round(y + flow.y);
      if (newX < 0 || newX >= simWidth || newY < 0 || newY >= simHeight) continue;
      //if it was lit up in a position, move that over to the new position
      if (history[1][simIndex(x, y)])
        history[0][simIndex(newX, newY)] = true;
    }
  }
  
  //draw the pixels to the image
  for (int x=outsideBuffer; x<simWidth-outsideBuffer; x++) {
    for (int y=outsideBuffer; y<simHeight-outsideBuffer; y++) {
      int i =simIndex(x, y);
      int n = (history[0][i] ? 8 : 0)
        + (history[1] != null && history[1][i] ? 4 : 0)
        + (history[2] != null && history[2][i] ? 2 : 0)
        + (history[3] != null && history[3][i] ? 1 : 0);
      int renderI =screenIndex(x-outsideBuffer, y-outsideBuffer);

      renderFrame.pixels[renderI] = amigaToColor(amiga[n]);
    }
  }
  renderFrame.updatePixels();
  
  //render it
  image(renderFrame, 0, 0);
  
   videoExport.saveFrame();
    if (frameCount > 60*10) {
        videoExport.endMovie();
        exit();
    }
}


int simIndex(int x, int y) { // for history[]
  return x + y * simWidth;
}   
int screenIndex(int x, int y) { // for renderFrame
  return x + y * width;
}      

// amiga colors
int[] amiga = {0x000, 0x001, 0x002, 0x003, 0x004, 0x005, 0x511, 0x522,
  0x533, 0x774, 0xAA5, 0xFD0, 0x03F, 0xF00, 0x0F0, 0xFFF};
color amigaToColor(int c) {
  return color(((c >> 8) & 15) * 17, ((c >> 4) & 15) * 17, (c & 15) * 17);
}
