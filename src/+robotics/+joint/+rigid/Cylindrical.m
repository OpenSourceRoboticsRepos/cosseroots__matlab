classdef Cylindrical < robotics.joint.rigid.RigidJoint
  %% CYLINDRICAL
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylindrical(varargin)
      %% CYLINDRICAL
      
      
      
      % Construct object
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 1 + 1 ...
        , 'NQdot' , 1 + 1 ...
        , 'NQddot', 1 + 1 ...
        , 'VisualShape', struct( ...
            'Pin'    , viz.body.Cylinder('Radius', 0.05, 'Height', 1.00) ...
          , 'Bearing', viz.body.CylindricalTube('InnerRadius', 0.05, 'OuterRadius', 0.10, 'Height', 0.10) ...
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
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, c)
      %% TFORMIMPL
      
      
      
      g = tform(rotm2quat(rotv2rotm(cat(1, c(1,:), repmat(obj.Axis, [ 1 , size(c, 2) ])))), obj.Axis .* c(2,:));
      
    end
    
    
    function q = randomStateImpl(obj)
      %% RANDOMSTATEIMPL
      
      
      
      q = JointState( ...
          [ ...
            randbnd([ -pi  , +pi  ], [ 1 , 1 ]) ; ...
            randbnd([ -1.0 , +1.0 ], [ 1 , 1 ]) ; ...
          ] ...
        , [ ...
            randbnd([ -pi  , +pi  ], [ 1 , 1 ]) ; ...
            randbnd([ -1.0 , +1.0 ], [ 1 , 1 ]) ; ...
          ] ...
        , [ ...
            randbnd([ -pi  , +pi  ], [ 1 , 1 ]) ; ...
            randbnd([ -1.0 , +1.0 ], [ 1 , 1 ]) ; ...
          ] ...
      );
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, c)
      %% DRAWIMPL
      
      
      
      % Group for joint's components
      h = hgtransform(ax, 'Tag', obj.Code, 'Matrix', tform2tmat(g));
      
      % Get transformation of right side
      gj = tform(obj, c);
      
      % Draw pin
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
    
    
    function redrawImpl(obj, h, t, g, c)
      %% REDRAWIMPL
      
      
      
      set(h, 'Matrix', tform2tmat(g));
      set(findobj(h, 'Tag', 'BearingTransformation'), 'Matrix', tform2tmat(tform(obj, c)));
      
    end
    
  end
  
end
