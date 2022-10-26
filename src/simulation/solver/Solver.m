classdef ( Abstract, Hidden ) Solver < smms.internal.Algorithm ...
    & smms.mixin.Parentable
  %% SOLVER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
%     % Time span of integration
%     TimeSpan (1, 2) double {mustBeFinite} = [ 0.0 , 1.0 ]
    
    % Fixed step size of simulator
    StepSize (1, 1) double {mustBeNonnegative,mustBeReal} = 50 * 1e-3
    
  end
  
end
