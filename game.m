clc; clear;

% TODO GET FEEDBACK ON THIS
should_bg_move = true;

game_over = true;

tilesize = 32;
game_zoom = 5;
bg_color = [0, 0, 0]; 
bg_rows = 16;
scene_size = [12, 16];

plane_id = 2;
cloud_id = 3;

clouds_per_row = 5;
starting_rows_with_clouds = 8;

% Cloud movement speed
cloud_interval = 0.9;
bg_moved = false;

% move_plane() expects keys in order: up left down right 
movement_keys = ['w', 'a', 's', 'd'];

scene = ones(scene_size); % size of the scene in tiles

% populate background matrix from the sprite sheet
% variables are used just in case a quick background size change is needed
% for [12, 16] matrix size
% reshape(17:16*13, 16, 12)'
background = reshape(scene_size(2)+1:scene_size(2)*(scene_size(1) + 1), scene_size(2), scene_size(1))';
background(scene_size(1), :) = ones(1, 16);

bg_next_row = bg_rows;

% define engine
sge = simpleGameEngine('sheet.png', tilesize, tilesize, game_zoom, bg_color);

drawScene(sge, background, scene);

score = 0;

while ishandle(sge.my_figure)

    scene = ones(scene_size);
    
    % Intro screen
    if game_over
        
        % hide bg for text
        missing_bg = background(7:12, :);
        background(7:12, :) = ones(6, 16);
        drawScene(sge, background, scene);

        intro_text = text(32*4.5, 32*9, "Welcome to Wildfire Air Service!", "FontSize", 32, "Units", "pixels");
        intro_text1 = text(32*2.25, 32*7, "Your job is to fly a plane carrying supplies to communities impacted by wildfires.", "FontSize", 16, "Units", "pixels");
        intro_text2 = text(32*1.75, 32*6, "As the pilot you must choose how much supplies to bring, but be careful! The more", "FontSize", 16, "Units", "pixels");
        intro_text3 = text(32*2.25, 32*5, "supplies you take, the less sturdy your plane will become. Survive the entire 25", "FontSize", 16, "Units", "pixels");
        intro_text4 = text(32*2.25, 32*4, "second journey while avoiding smoke clouds with wasd on the keyboard to win!", "FontSize", 16, "Units", "pixels");
        intro_text5 = text(32*8.1, 32*2, "Press Enter to Continue", "FontSize", 26, "Units", "pixels");

        % wait for enter
        key = '';
        while ~strcmp(key, 'return')
            key = getKeyboardInput(sge);
        end
        
        % restore bg
        background(7:12, :) = missing_bg;
        drawScene(sge, background, scene);
        
        delete(intro_text);
        delete(intro_text1);
        delete(intro_text2);
        delete(intro_text3);
        delete(intro_text4);
        delete(intro_text5);

        game_over = false;
    end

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

    % plane start pos
    scene(11, 8) = plane_id;

    % fill the starting rows with clouds
    for i = 1:starting_rows_with_clouds
        scene(i, :) = place_clouds(scene_size(2), clouds_per_row, cloud_id);
    end
    
    drawScene(sge, scene);
    cloud_timer = tic;
    background_timer = tic;
    
    game_time = 25;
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

    
    % MAIN GAMEPLAY LOOP
    while health > 0 && toc(game_timer) < game_time && ishandle(sge.my_figure)

        move_onto_cloud = false;
        [scene, hit_cloud] = move_plane(scene, plane_id, cloud_id, movement_keys, sge);
    
        %check if window is closed
        if ~ishandle(sge.my_figure)
             break;
        end
        
        % Moves clouds and background
        if toc(cloud_timer) >= cloud_interval
            % clouds
            [scene, move_onto_cloud] = move_clouds(scene, plane_id, cloud_id, clouds_per_row);
            cloud_timer = tic;

            % background
            if (bg_moved && should_bg_move) 
                background(2:(scene_size(1)-1), :) = background(1:(scene_size(1)-2), :);
                background(1, :) = bg_next_row * scene_size(2) + 1 : (bg_next_row + 1) * scene_size(2);
    
                bg_next_row = bg_next_row - 1;
                if bg_next_row == 0
                    bg_next_row = bg_rows;
                end
            end
            bg_moved = ~bg_moved;
        end
        
        % hit cloud
        if hit_cloud || move_onto_cloud
            health = health - 1;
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

    % if window is open handle the restart
    if ishandle(sge.my_figure)

        if health <= 0
            title('Game Over! Press ENTER to replay');

            game_over = true;
        else
            score = score + supplies * 100;
            score_text.String = "Score: " + num2str(score);
            title('Mission Complete! Press ENTER to replay');
        end

        key = '';

        while ~strcmp(key, 'return') && ishandle(sge.my_figure)
            key = getKeyboardInput(sge);
        end

        delete([score_text, time_remaining_text, health_text]);
        title('');
    end
    
end
