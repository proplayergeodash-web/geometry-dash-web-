<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Geometry Dash Web</title>
<style>
  body { margin:0; background:#0a0a1a; overflow:hidden; }
  canvas { display:block; margin:auto; background:#0a0a1a; }
</style>
</head>
<body>
<canvas id="game" width="1000" height="500"></canvas>
<script>
const canvas = document.getElementById("game");
const ctx = canvas.getContext("2d");

let player = {x:150, y:350, size:30, velY:0, rotation:0};
let gravity = 0.7;
let jump = -13;
let onGround = true;
let mode = "cube";

let level = [
  {type:"spike", x:600},
  {type:"orb", x:800, y:250},
  {type:"spike", x:1000}
];

let speed = 6;
let state = "menu";
let editor = false;

function drawText(text,x,y){
  ctx.fillStyle = "white";
  ctx.font = "30px Arial";
  ctx.fillText(text,x,y);
}

function reset(){
  player.y = 350;
  player.velY = 0;
  onGround = true;
  mode = "cube";
}

function update(){
  ctx.fillStyle = "#0a0a1a";
  ctx.fillRect(0,0,canvas.width,canvas.height);

  if(state === "menu"){
    drawText("GEOMETRY DASH", 350, 200);
    drawText("SPACE para jugar", 360, 250);
    drawText("E = editor", 420, 300);
  }

  if(state === "play"){
    if(mode === "cube") player.velY += gravity;
    else player.velY = keys["Space"] ? -6 : 6;

    player.y += player.velY;

    if(player.y >= 350){
      player.y = 350;
      player.velY = 0;
      onGround = true;
    }

    for(let obj of level){
      obj.x -= speed;

      if(obj.type === "spike"){
        ctx.fillStyle = "purple";
        ctx.beginPath();
        ctx.moveTo(obj.x,380);
        ctx.lineTo(obj.x+15,350);
        ctx.lineTo(obj.x+30,380);
        ctx.fill();

        if(player.x < obj.x+30 && player.x+30 > obj.x && player.y < 380 && player.y+30 > 350){
          state = "gameover";
        }
      }

      if(obj.type === "orb"){
        ctx.fillStyle = "yellow";
        ctx.beginPath();
        ctx.arc(obj.x+10,obj.y+10,10,0,Math.PI*2);
        ctx.fill();
      }
    }

    ctx.fillStyle = "cyan";
    ctx.fillRect(player.x, player.y, player.size, player.size);

    drawText("Modo: "+mode,20,30);
    if(editor) drawText("EDITOR",20,60);
  }

  if(state === "gameover"){
    drawText("GAME OVER",400,220);
    drawText("R para reiniciar",380,260);
  }

  requestAnimationFrame(update);
}

let keys = {};

document.addEventListener("keydown", e=>{
  keys[e.code] = true;

  if(state === "menu" && e.code === "Space"){
    state = "play";
    reset();
  }

  if(state === "play"){
    if(e.code === "Space" && mode === "cube" && onGround){
      player.velY = jump;
      onGround = false;
    }

    if(e.code === "KeyM"){
      mode = mode === "cube" ? "ship" : "cube";
    }

    if(e.code === "KeyE"){
      editor = !editor;
    }
  }

  if(state === "gameover" && e.code === "KeyR"){
    state = "menu";
  }
});

document.addEventListener("keyup", e=> keys[e.code] = false);

canvas.addEventListener("click", e=>{
  if(editor){
    let rect = canvas.getBoundingClientRect();
    let x = e.clientX - rect.left;
    let y = e.clientY - rect.top;

    if(y > 300) level.push({type:"spike", x:x});
    else level.push({type:"orb", x:x, y:y});
  }
});

update();
</script>
</body>
</html>
