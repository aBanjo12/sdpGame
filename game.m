clc; clear;

% Testing GitHub connection

tilesize = 32;
game_zoom = 5;
bg_color = [0, 0, 0]; 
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
background = reshape(17:16*13, 16, 12)';
background(12, :) = ones(1, 16);

% define engine
sge = simpleGameEngine('sheet.png', tilesize, tilesize, game_zoom, bg_color);

drawScene(sge, background, scene);

score = 0;

while ishandle(sge.my_figure)

    supplies = 1;
    key = '';

    while ~strcmp(key, 'return') && ishandle(sge.my_figure)

        title("Supplies: " + num2str(supplies) + ...
            " | Press 1-4 to select, Enter to start");

        key = getKeyboardInput(sge);

        if strcmp(key, '1')
            supplies = 1;
        elseif strcmp(key, '2')
            supplies = 2;
        elseif strcmp(key, '3')
            supplies = 3;
        elseif strcmp(key, '4')
            supplies = 4;
        end
    end

    if ~ishandle(sge.my_figure)
        break;
    end

    guidata(sge.my_figure, 0);

    scene = ones(scene_size);

    % placeholder plane start pos
    scene(11, 8) = plane_id;

    % fill the starting rows with clouds
    for i = 1:starting_rows_with_clouds
        scene(i, :) = place_clouds(scene_size(2), clouds_per_row, cloud_id);
    end
    
    drawScene(sge, scene);
    cloud_timer = tic;
    
    game_time = 60;
    health = 6 - supplies; 
    
    % cell array of arguments to pass to text()
    text_args = {'FontSize', 22, 'Color', 'white', 'Units', 'pixels'};
    
    score_text = text(5, 32, "Score: " + num2str(score), text_args{:});
    time_remaining_text = text(180, 32, "Time Remaining: " + num2str(game_time), text_args{:});
    health_text = text(500, 32, "Health: " + num2str(health), text_args{:});
    game_title = title("Wildfire Air Service", 'FontSize', 22);
    
    game_timer = tic;
    
    %%TODO - Should nest another while to implement the select supply screen of the
    %% game, so the main game while loop should be inside another while loop for the main menu/selection screen
    
   
    %YO Player uses 1,2,3,4,5 (num keys) to determine either x1 x2 x3... etc
    %amount of supplies to deliver. --> should effect the health of the player
    %during the game.
    %%presses enter the game moves onto the main gam
    
        while health > 0 && toc(game_timer) < game_time && ishandle(sge.my_figure)

            move_onto_cloud = false;
            [scene, hit_cloud] = move_plane(scene, plane_id, cloud_id, movement_keys, sge);
        
            %check if window is closed
            if ~ishandle(sge.my_figure)
                 break;
            end

            % Moves clouds
            if toc(cloud_timer) >= cloud_interval
                [scene, move_onto_cloud] = move_clouds(scene, plane_id, cloud_id, clouds_per_row);
                cloud_timer = tic;
            end
            
            % hit cloud
            if hit_cloud || move_onto_cloud
                health = health-1;
                health_text.String = "Health: " + num2str(health);
            end
        
            % Updated scene
            drawScene(sge, background, scene);
            time_remaining_text.String = "Time Remaining: " + num2str(game_time - toc(game_timer), '%.1f');
            pause(0.001);
    
            %%the game clear condition: when the timer reaches near 3 seconds
            %%close to 0 the game should stop generating clouds and at 0 the
            %%game should say "good job" idk
        end

        if ishandle(sge.my_figure)

            if health <= 0
                title('Game Over! Press ENTER to replay');
            else
                score = score + supplies * 100;
                score_text.String = "Score: " + num2str(score);
                title('Mission Complete! Press ENTER to replay');
            end

            key = '';

            while ~strcmp(key, 'return') && ishandle(sge.my_figure)
                key = getKeyboardInput(sge);
            end

            if ishandle(sge.my_figure)
                delete([score_text, time_remaining_text, health_text]);
                title('');
            end
        end
    
end
