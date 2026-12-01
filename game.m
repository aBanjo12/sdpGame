clc; clear;

tilesize = 32;
game_zoom = 5;
bg_color = [20, 150, 20]; % rgb (green ish)
scene_size = [12, 16];

plane_id = 2;
cloud_id = 3;

clouds_per_row = 5;
starting_rows_with_clouds = 8;

% move_plane() expects keys in order: up left down right 
movement_keys = ['w', 'a', 's', 'd'];

scene = ones(scene_size); % size of the scene in tiles

% define engine
sge = simpleGameEngine('sprites.png', tilesize, tilesize, game_zoom, bg_color);

% placeholder plane start pos
scene(12, 8) = 2;

% fill the starting rows with clouds
for i = 1:starting_rows_with_clouds
    scene(i, :) = place_clouds(scene_size(2), clouds_per_row, cloud_id);
end

drawScene(sge, scene);
while 1
    [scene, ~] = move_plane(scene, plane_id, cloud_id, movement_keys, sge);
    drawScene(sge, scene);
end