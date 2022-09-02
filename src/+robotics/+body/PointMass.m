classdef PointMass < robotics.body.RigidBody
  %% POINTMASS
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PointMass(m, varargin)
      %% POINTMASS
      
      
      
      % Construct object
      obj@robotics.body.RigidBody();
      
      % Create visualization
      vs = viz.shape.PointMass();
      
      % Set defaults
      set( ...
          obj ...
        , 'VisualShape'         , vs ...
        , 'SpatialInertiaMatrix', spatialinertiamatrix(vs, m) ...
      );
      
      % Set user-defined properties
      if nargin > 0 
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
