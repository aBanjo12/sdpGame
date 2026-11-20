% returns array for a row of size row_size where there are num_clouds
% elements of cloud_sprite_id randomly distributed and the rest is 1

% row_size: width of scene
% num_clouds: number of clouds to generate in a row
% cloud_sprite_id: the sprite id for a cloud
function row = place_clouds(row_size, num_clouds, cloud_sprite_id)
    cloud_count = 0; 
    row = ones([row_size, 1]); % define empty array for clouds
    
    while cloud_count < num_clouds
        %get random index in row
        index = randi([1, row_size]);
        
        % regenerate if index is already a cloud
        while row(index) == cloud_sprite_id
            index = randi([1, row_size]);
        end
        
        row(index) = cloud_sprite_id;
        cloud_count = cloud_count + 1;
    end
end