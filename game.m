clc; clear;

% Testing GitHub connection

tilesize = 32;
game_zoom = 5;
bg_color = [20, 150, 20]; % rgb (green ish)
scene_size = [12, 16];

plane_id = 2;
cloud_id = 3;

clouds_per_row = 4;
starting_rows_with_clouds = 8;

% Cloud movement speed
cloud_interval = 0.9;

% move_plane() expects keys in order: up left down right 
movement_keys = ['w', 'a', 's', 'd'];

scene = ones(scene_size); % size of the scene in tiles

% define engine
sge = simpleGameEngine('sprites.png', tilesize, tilesize, game_zoom, bg_color);

% placeholder plane start pos
scene(12, 8) = plane_id;

% fill the starting rows with clouds
for i = 1:starting_rows_with_clouds
    scene(i, :) = place_clouds(scene_size(2), clouds_per_row, cloud_id);
end

drawScene(sge, scene);
cloud_timer = tic;

while 1
    [scene, ~] = move_plane(scene, plane_id, cloud_id, movement_keys, sge);

    % Moves clouds
    if toc(cloud_timer) >= cloud_interval
        [scene, ~] = move_clouds(scene, plane_id, cloud_id, ...
            clouds_per_row);
        cloud_timer = tic;
    end

    % Updated scene
    drawScene(sge, scene);
    pause(0.001);
end