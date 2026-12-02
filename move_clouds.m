function [scene, hit_cloud] = move_clouds(scene, plane_id, cloud_id, clouds_per_row)
%MOVE_CLOUDS moves the clouds down towards the player

% Find the airplane
[row, col] = find(scene == plane_id);

% remove the airplane
scene(row, col) = 1;

% Move all clouds down by one row
scene(2:end-1, :) = scene(1:end-2, :);

% Place a new random row of clouds
scene(1, :) = place_clouds(size(scene, 2), clouds_per_row, cloud_id);

% Check if a cloud moved onto the airplane
hit_cloud = scene(row, col) == cloud_id;

% Restore the airplane
scene(row, col) = plane_id;

end