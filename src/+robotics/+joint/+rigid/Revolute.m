classdef Revolute < robotics.joint.rigid.RigidJoint
  %% REVOLUTE
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Axis of deformation
    Axis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Revolute(varargin)
      %% REVOLUTECYLINDRICAL
      
      
      
      % Construct object
      obj@robotics.joint.rigid.RigidJoint( ...
          'NQ'    , 0 + 1 ...
        , 'NQdot' , 0 + 1 ...
        , 'NQddot', 0 + 1 ...
        , 'VisualShape', struct( ...
            'Pin'    , viz.body.Cylinder('Radius', 0.05, 'Height', 0.20) ...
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
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tparImpl(obj, c)
      %% TPARIMPL
      
      
      
      g = rotm2tpar(axang2rotm(cat(1, repmat(obj.Axis, [ 1 , size(c, 2) ]), c(1,:))));
      
    end
    
    
    function q = randomStateImpl(obj)
      %% RANDOMSTATEIMPL
      
      
      
      q = JointState( ...
          randbnd([ -pi , +pi ]) ...
        , randbnd([ -pi , +pi ]) ...
        , randbnd([ -pi , +pi ]) ...
      );
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, c)
      %% DRAWIMPL
      
      
      
      % Group for joint's components
      h = hgtransform(ax, 'Tag', obj.Code, 'Matrix', tpar2tmat(g));
      
      % Get transformation of right side
      gj = tpar(obj, c);
      
      % Draw pin
      hp = draw(obj.VisualShape.Pin, ax, 'Tag', 'Pin');
      % Fix XYZ coordinates of vertices to match those of the joint's axis
      set( ...
          hp ...
        , 'Vertices', circshift(get(hp, 'Vertices'), find(obj.Axis), 2) ...
      );
      set(hp, 'Parent', h);
      
      % Draw bearing
      hbr = hgtransform(ax, 'Tag', 'BearingTransformation', 'Parent', h, 'Matrix', tpar2tmat(gj));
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
      
      
      
      set(h, 'Matrix', tpar2tmat(g));
      set(findobj(h, 'Tag', 'BearingTransformation'), 'Matrix', tpar2tmat(tpar(obj, c)));
      
    end
    
  end
  
end
