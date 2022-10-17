classdef Spherical < robotics.joint.rigid.RigidJoint
  %% SPHERICAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Spherical(varargin)
      %% SPHERICAL
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'Code'  , 'S' ...
        , 'NQ'    , 4 + 0 ...
        , 'NQdot' , 3 + 0 ...
        , 'NQddot', 3 + 0 ...
        , 'VisualShape', struct( ...  
            'Pin'     , viz.body.Ball('Radius', 0.10) ...
          , 'Bearing' , viz.body.Ball('Radius', 0.15) ...
        ) ...
        , 'S', [ ...
            1 , 0 , 0 ; ...
            0 , 1 , 0 ; ...
            0 , 0 , 1 ; ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
          ] ...
        , 'Sdot', [ ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
          ] ...
        , 'T', [ ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
            0 , 0 , 0 ; ...
            1 , 0 , 0 ; ...
            0 , 1 , 0 ; ...
            0 , 0 , 1 ; ...
          ] ...
      );
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tparImpl(obj, c)
      %% TPARIMPL
      
      
      
      g = quat2tpar(c);
      
    end
    
    
    function q = randomStateImpl(obj)
      %% RANDOMSTATEIMPL
      
      
      
      q = JointState(quatrand(), twistrand(), twistrand());
      
    end
    
    
    function q = initialStateImpl(obj)
      %% INITIALSTATEIMPL
      
      
      
      q = JointState(quatzeros(), zeros(obj.NQdot, 1), zeros(obj.NQddot, 1));
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, c)
      %% DRAWIMPL
      
      
      
      % Group for joint's components
      h = hgtransform(ax, 'Tag', obj.Code, 'Matrix', tpar2tmat(g));
      
      % Get transformation of right side
      gj = tpar(obj, c);
      
      % Draw pin
      hp = draw(obj.VisualShape.Pin, ax, 'Tag', 'Pin');
      set(hp, 'Parent', h);
      
      % Draw bearing
      hbr = hgtransform(ax, 'Tag', 'BearingTransformation', 'Parent', h, 'Matrix', tpar2tmat(gj));
      hb = draw(obj.VisualShape.Bearing, ax, 'Tag', 'Bearing');
      set(hb, 'Parent', hbr);
      
    end
    
    
    function redrawImpl(obj, h, t, g, c)
      %% REDRAWIMPL
      
      
      
      set(h, 'Matrix', tpar2tmat(g));
      set(findobj(h, 'Tag', 'BearingTransformation'), 'Matrix', tpar2tmat(tpar(obj, c)));
      
    end
    
  end
  
end
