classdef World < robotics.body.Body
  %% WORLD
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % World configuration
    X0 (:, 1)
    
    % Variation of world
    vX0 (:, :)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = World(varargin)
      %% WORLD
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      % Construct object
      obj@robotics.body.Body();
      
      % Set defaults
      set( ...
        obj ...
        ,  'X0', makestate('Kinematics', 1) ...
        , 'vX0', makestate('KinematicsVariation', 0) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
