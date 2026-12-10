# Melon Recreation

Recreation of a small section of an Amiga Demo scene created by [Melon](https://www.youtube.com/@delamelon2), titled [*Fisherhawk Dr.*](https://www.youtube.com/watch?v=c7rBAwwgJPE)
![alt text](documentation/original.jpeg)

I was fascinated by the visual effect and recreated it in Processing. Here is a short example of what the code creates:


<video src="./documentation/output.mp4" width="640" height="360" controls></video>


## Psuedocode-ish

```
- Set up a (n+5) by (n+5) boolean grid, and store the its last 4 states.
- Every frame add in pixels from random noise into the 5-pixel border around the n by n grid. These won't be rendered, but give the illusion of pixels constantly being fed in. 
- Then apply a cardinal direction movement vector to ~(32x30) block chunks of the grid
- Every frame offset the grid by [0,32] pixels, so the edges of the chunks dont create seams.
- Loop through the boolean grid and actual render the pixels (colors are decided for each pixel by looking at how many of the last 4 frames it was occupied during. Occupied during all 4 frames = white, occupied with only 1 of them = brownish, etc.)
```
