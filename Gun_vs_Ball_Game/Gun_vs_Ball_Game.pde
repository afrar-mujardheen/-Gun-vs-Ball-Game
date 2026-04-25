// Gun vs Ball Game for Processing
int gunX = 20, gunY = 225, gunW = 40, gunH = 50;
ArrayList<Bullet> bullets = new ArrayList<Bullet>();
ArrayList<Ball> balls = new ArrayList<Ball>();
ArrayList<Star> stars = new ArrayList<Star>();

int score = 0, highScore = 0;
boolean gameRunning = true;
boolean upPressed = false, downPressed = false;
int lastBallTime = 0;

void setup() {
  size(800, 500);
  for(int i = 0; i < 100; i++) {
    stars.add(new Star(random(width), random(height), random(1, 3)));
  }
}

void draw() {
  // Gradient background
  for (int i = 0; i <= height; i++) {
    float inter = map(i, 0, height, 0, 1);
    color c = lerpColor(color(12, 20, 69), color(88, 24, 69), inter);
    stroke(c);
    line(0, i, width, i);
  }
  
  // Stars
  noStroke();
  fill(255, 150);
  for(Star s : stars) {
    circle(s.x, s.y, s.size);
  }
  
  if (gameRunning) {
    updateGame();
  }
  
  // Draw gun with glow
  fill(255, 215, 0, 100);
  rect(gunX-5, gunY-5, gunW+10, gunH+10, 10);
  fill(244, 211, 94);
  rect(gunX, gunY, gunW, gunH, 8);
  rect(gunX + gunW, gunY + 18, 25, 14); // barrel
  
  // Draw bullets
  for (int i = bullets.size()-1; i >= 0; i--) {
    Bullet b = bullets.get(i);
    fill(238, 150, 75, 100);
    rect(b.x - 10, b.y, b.w + 10, b.h);
    fill(255, 200, 100);
    rect(b.x, b.y, b.w, b.h);
    b.update();
    if (b.x > width) bullets.remove(i);
  }
  
  // Draw balls
  for (int i = balls.size()-1; i >= 0; i--) {
    Ball ball = balls.get(i);
    fill(249, 87, 56, 100);
    circle(ball.x, ball.y, (ball.r + 5) * 2);
    fill(249, 87, 56);
    circle(ball.x, ball.y, ball.r * 2);
    ball.update();
    
    // Ball hits gun = game over
    if (ball.x - ball.r < gunX + gunW && ball.x + ball.r > gunX && 
        ball.y + ball.r > gunY && ball.y - ball.r < gunY + gunH) {
      gameRunning = false;
      if (score > highScore) highScore = score;
    }
    
    // Ball off screen
    if (ball.x + ball.r < 0) balls.remove(i);
    
    // Bullet hits ball
    for (int j = bullets.size()-1; j >= 0; j--) {
      Bullet b = bullets.get(j);
      float d = dist(b.x, b.y, ball.x, ball.y);
      if (d < ball.r) {
        bullets.remove(j);
        balls.remove(i);
        score++;
        break;
      }
    }
  }
  
  // Score
  fill(0);
  textSize(24);
  text("Score: " + score, 22, 42);
  text("High Score: " + highScore, 22, 72);
  fill(255);
  text("Score: " + score, 20, 40);
  text("High Score: " + highScore, 20, 70);
  
  // Instructions
  textSize(14);
  fill(255, 180);
  text("Arrow Up/Down = Move   Space = Shoot   R = Restart", 20, 480);
  
  // Game over screen
  if (!gameRunning) {
    fill(0, 150);
    rect(0, 0, width, height);
    fill(255, 0, 0);
    textSize(60);
    textAlign(CENTER);
    text("Game Over", width/2, 200);
    fill(255);
    textSize(24);
    text("Final Score: " + score, width/2, 250);
    text("Press R to Restart", width/2, 300);
    textAlign(LEFT);
  }
}

void updateGame() {
  // Move gun
  if (upPressed && gunY > 0) gunY -= 7;
  if (downPressed && gunY < height - gunH) gunY += 7;
  
  // Spawn balls every 1.2 seconds
  if (millis() - lastBallTime > 1200) {
    int size = int(random(15, 40));
    balls.add(new Ball(width, random(size, height - size), size, random(2, 6)));
    lastBallTime = millis();
  }
}

void keyPressed() {
  if (keyCode == UP) upPressed = true;
  if (keyCode == DOWN) downPressed = true;
  if (key == ' ' && gameRunning) {
    bullets.add(new Bullet(gunX + gunW, gunY + gunH/2 - 2));
  }
  if (key == 'r' || key == 'R') {
    restartGame();
  }
}

void keyReleased() {
  if (keyCode == UP) upPressed = false;
  if (keyCode == DOWN) downPressed = false;
}

void restartGame() {
  score = 0;
  gunY = 225;
  bullets.clear();
  balls.clear();
  gameRunning = true;
}

class Bullet {
  float x, y, w = 12, h = 4;
  Bullet(float x, float y) {
    this.x = x; this.y = y;
  }
  void update() {
    x += 12;
  }
}

class Ball {
  float x, y, r, speed;
  Ball(float x, float y, float r, float speed) {
    this.x = x; this.y = y; this.r = r; this.speed = speed;
  }
  void update() {
    x -= speed;
  }
}

class Star {
  float x, y, size;
  Star(float x, float y, float size) {
    this.x = x; this.y = y; this.size = size;
  }
}
