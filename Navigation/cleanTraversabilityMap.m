function imFilled = cleanTraversabilityMap(imSlope,se,perimeterSizeThreshold)

% Use imopen to remove narrow passages that probably aren't roads
imNarrow = imopen(imSlope,se);
%imshow(imNarrow)
%title("Remove Narrow Passages")

% Remove isolated areas detached from the main traversable sections
imHoles = ~imfill(~imNarrow,"holes");
%imshow(imHoles)
%title("Remove Detached and Isolated Areas")

% Use bwboundaries to identify any holes that might remain
[B,~,~,~] = bwboundaries(imHoles);
[val,idx] = sort(cellfun(@(x)size(x,1),B));

% Remove interior occupied regions with small boundaries
i = 1;
seedPts = zeros(0,2);
while (val(i) < perimeterSizeThreshold)
    ij = B{idx(i)};
    seedPts = [seedPts; ij(1,:)]; %#ok<AGROW>
    i = i + 1;
end

% Use imdilate to reinforce and clearly define any remaining boundaries.
diskRadius = 3;
pixelConnectivity = 4;
imFilled = ~imdilate(bwmorph(~imfill(imHoles,seedPts,pixelConnectivity),"bridge"),ones(diskRadius));
end