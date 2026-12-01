function [scene, moved_onto_cloud] = move_plane(scene, plane_id, cloud_id, movement_keys, sge)
    moved_onto_cloud = 0;
    
    % find plane
    [row, col] = find(scene == plane_id);
    scene_rows = size(scene, 1);
    scene_cols = size(scene, 2);

    move_dirs = zeros(1, 4);

    % up
    move_dirs(1) = row > 1;
    % left
    move_dirs(2) = col > 1;
    % down
    move_dirs(3) = row < scene_rows;
    % right
    move_dirs(4) = col < scene_cols;
    
    % get input until it's a movement key (THIS WILL CHANGE LATER)
    key = getKeyboardInput(sge);
    index = find(movement_keys == key, 1);
    while isempty(index)
        key = getKeyboardInput(sge);
        index = find(movement_keys == key, 1);
    end

    %disp(key)
    
    % move plane in scene
    if move_dirs(index)
        scene(row, col) = 1;
        if mod(index, 2) == 0
            col = col + (index - 3);
        else
            row = row + (index - 2);
        end

        moved_onto_cloud = scene(row, col) == cloud_id;
        scene(row, col) = plane_id;
    end
end