classdef Prismatic < robotics.joint.rigid.RigidJoint
  %% PRISMATIC
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Prismatic(varargin)
      %% PRISMATIC
      
      
      
      % Construct object
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 1 + 0 ...
        , 'NQdot' , 1 + 0 ...
        , 'NQddot', 1 + 0 ...
        , 'VisualShape', struct( ...
            'Pin'    , viz.body.Cuboid('Width', 0.05, 'Depth', 0.05, 'Height', 1.00) ...
          , 'Bearing', viz.body.Cuboid('Width', 0.10, 'Dept', 0.10, 'Height', 0.10) ...
        ) ...
      );
      
      % Set defaults
      set( ...
          obj ...
        , 'Axis', delta(1, 3) ...
      );
    
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = trans2tform(obj.Axis .* q(1,:));
      
    end
    
    
    function q = randomStateImpl(obj)
      %% RANDOMSTATEIMPL
      
      
      
      q = JointState( ...
          randbnd([ -1.00 , +1.00 ]) ...
        , randbnd([ -1.00 , +1.00 ]) ...
        , randbnd([ -1.00 , +1.00 ]) ...
      );
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, q)
      %% DRAWIMPL
      
      
      
      % Group for joint's components
      h = hgtransform(ax, 'Tag', obj.Code, 'Matrix', tform2tmat(g));
      
      % Get transformation of right side
      gj = tform(obj, q);
      
      % Draw shaft
      hp = draw(obj.VisualShape.Pin, ax, 'Tag', 'Pin');
      % Fix XYZ coordinates of vertices to match those of the joint's axis
      v = get(hp, 'Vertices');
      set( ...
          hp ...
        , 'Vertices', circshift(v + repmat([0.0, 0.0, 0.50], size(v, 1), 1), find(obj.Axis), 2) ...
      );
      set(hp, 'Parent', h);
      
      % Draw bearing
      hbr = hgtransform(ax, 'Tag', 'BearingTransformation', 'Parent', h, 'Matrix', tform2tmat(gj));
      hb = draw(obj.VisualShape.Bearing, ax, 'Tag', 'Bearing');
      % Fix XYZ coordinates of vertices to match those of the joint's axis
      set( ...
          hb ...
        , 'Vertices', circshift(get(hb, 'Vertices'), find(obj.Axis), 2) ...
      );
      set(hb, 'Parent', hbr);
      
    end
    
    
    function redrawImpl(obj, h, t, g, q)
      %% REDRAWIMPL
      
      
      
      set(h, 'Matrix', tform2tmat(g));
      set(findobj(h, 'Tag', 'BearingTransformation'), 'Matrix', tform2tmat(tform(obj, q)));
      
    end
    
  end
  
end
