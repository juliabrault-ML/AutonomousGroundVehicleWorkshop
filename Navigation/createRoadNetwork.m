function [sparseGraph, edgeList, nodes, cachedPaths] = createRoadNetwork(binMap,imFilled,minBranchLength)

% Convert cleaned traversability map into a skeleton using bwskel
rawSkel = bwskel(imFilled,MinBranchLength=minBranchLength);
se = strel("disk",3);

% Add connectivity information to the skeleton
% Use bwmorph to identify branch points
branchPts = bwmorph(rawSkel,"branchpoints");
% Use bwmorph to identify end points of the paths
endPts = bwmorph(rawSkel,"endpoints");
%[val,idx] = sort(cellfun(@(x)size(x,1),B));

% Extract edges from the skeleton using the custom Skel2Edges function
[edgeList,cleanSkel] = skel2Edges(rawSkel);

% Convert edges to navigation graph
localEdgeList = edgeList;
for i = 1:numel(edgeList)
    localEdgeList(i).Path = grid2local(binMap,edgeList(i).Path);
end
%maxEdgeSize = 25;
[nodes,edges,edge2pathIdx,cachedPaths] = edge2GraphData(localEdgeList);
pathCosts = [arrayfun(@(x)sum(vecnorm(diff(x.Path,1),2,2)),cachedPaths); 0];
edgeCosts = pathCosts(edge2pathIdx);
stateTable = table(nodes,VariableNames="StateVector");
linkTable = table(edges,edgeCosts,edge2pathIdx(:), ...
    VariableNames=["EndStates","Weight","Edge2PathIdx"]);
sparseGraph = navGraph(stateTable,linkTable);

end