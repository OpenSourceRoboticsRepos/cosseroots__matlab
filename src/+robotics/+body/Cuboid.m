classdef Cuboid < robotics.body.RigidBody
  %% CUBOID
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cuboid(m, w, d, h, varargin)
      %% CUBOID
      
      
      
      % Construct object
      obj@robotics.body.RigidBody();
      
      % Create visual shape
      vs = viz.shape.Cuboid('Width', w, 'Depth', d, 'Height', h);
      
      % Set defaults
      set( ...
          obj ...
        , 'VisualShape'         , vs ...
        , 'SpatialInertiaMatrix', spatialinertiamatrix(vs, m) ...
      );
      
      % Set user-defined properties
      if nargin > 4
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
