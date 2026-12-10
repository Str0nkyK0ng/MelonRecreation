int cols, rows;
int[] fdx, fdy;                       // one arrow per block, in whole pixels

int framesPerEditFlow=600;
int editsPerEdit=10;

void initFlow() {
  // add one extra block so the random shift never runs off the table
  cols = ceil(simWidth  / blockSize.x) + 1;
  rows = ceil(simHeight / blockSize.y) + 1;
  fdx = new int[cols * rows];
  fdy = new int[cols * rows];
  for (int i = 0; i < fdx.length; i++) {
    fdx[i] = floor(random(-2, 3));    // -1, 0 or 1
    fdy[i] = floor(random(-2, 3));
  }
}

void editFlow() {
  if (frameCount % framesPerEditFlow != 0) return;
  int count = floor(random(10));       // a few edits per step
  for (int k = 0; k < count; k++) {
    int i = floor(random(fdx.length));
    int delta = random(1) < 0.5 ? -1 : 1;
    if (random(1) < 0.5) fdx[i] = constrain(fdx[i] + delta, -3, 3);
    else                 fdy[i] = constrain(fdy[i] + delta, -3, 3);
  }
}

PVector GetFloww(float x, float y) {
  int c = floor(x / blockSize.x);
  int r = floor(y / blockSize.y);
  int i = c + r * cols;
  return new PVector(fdx[i], fdy[i]);
}
