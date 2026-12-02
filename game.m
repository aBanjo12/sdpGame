clc; clear;

% Testing GitHub connection

tilesize = 32;
game_zoom = 5;
bg_color = [20, 150, 20]; % rgb (green ish)
scene_size = [12, 16];

plane_id = 2;
cloud_id = 3;

clouds_per_row = 5;
starting_rows_with_clouds = 8;

% Cloud movement speed
cloud_interval = 0.9;

% move_plane() expects keys in order: up left down right 
movement_keys = ['w', 'a', 's', 'd'];

scene = ones(scene_size); % size of the scene in tiles

% define engine
sge = simpleGameEngine('sprites.png', tilesize, tilesize, game_zoom, bg_color);

% placeholder plane start pos
scene(11, 8) = plane_id;

% fill the starting rows with clouds
for i = 1:starting_rows_with_clouds
    scene(i, :) = place_clouds(scene_size(2), clouds_per_row, cloud_id);
end

drawScene(sge, scene);
cloud_timer = tic;

score = 0;
game_time = 60;
health = 5;

% cell array of arguments to pass to text()
text_args = {'FontSize', 22, 'Color', 'white', 'Units', 'pixels'};

score_text = text(5, 32, "Score: " + num2str(score), text_args{:});
time_remaining_text = text(180, 32, "Time Remaining: " + num2str(game_time), text_args{:});
health_text = text(500, 32, "Health: " + num2str(health), text_args{:});

game_timer = tic;

%%TODO - Should nest another while to implement the select supply screen of the
%% game, so the main game while loop should be inside another while loop for the main menu/selection screen

while 1
    

    while 1
        move_onto_cloud = false;
        
        [scene, hit_cloud] = move_plane(scene, plane_id, cloud_id, movement_keys, sge);
    
        % Moves clouds
        if toc(cloud_timer) >= cloud_interval
            [scene, move_onto_cloud] = move_clouds(scene, plane_id, cloud_id, clouds_per_row);
            cloud_timer = tic;
        end
        
        if hit_cloud || move_onto_cloud
            health = health-1;
            if health <= 0
                close % TEMP (game end, option to restart)
            end
            health_text.String = "Health: " + num2str(health);
        end
    
        % Updated scene
        drawScene(sge, scene);
        time_remaining_text.String = "Time Remaining: " + num2str(game_time - toc(game_timer), '%.1f');
        pause(0.001);
    end

end