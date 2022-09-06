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
        , 'Q0'    , robotics.state.joint(quatunit(), zeros(3, 1), zeros(3, 1)) ...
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
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = quat2tform(q);
      
    end
    
    
    function q = randQImpl(obj)
      %% RANDQIMPL
      
      
      
      q = quatrand();
      
    end
    
    
    function q = q0Impl(obj)
      %% Q0IMPL
      
      
      
      q = robotics.state.joint(quatunit(), zeros(obj.NQdot, 1), zeros(obj.NQddot, 1));
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, q)
      %% DRAWIMPL
      
      
      
      % Group for joint's components
      h = hgtransform(ax, 'Tag', obj.Code, 'Matrix', tform2tmat(g));
      
      % Get transformation of right side
      gj = tform(obj, q);
      
      % Draw pin
      hp = draw(obj.VisualShape.Pin, ax, 'Tag', 'Pin');
      set(hp, 'Parent', h);
      
      % Draw bearing
      hbr = hgtransform(ax, 'Tag', 'BearingTransformation', 'Parent', h, 'Matrix', tform2tmat(gj));
      hb = draw(obj.VisualShape.Bearing, ax, 'Tag', 'Bearing');
      set(hb, 'Parent', hbr);
      
    end
    
    
    function redrawImpl(obj, h, t, g, q)
      %% REDRAWIMPL
      
      
      
      set(h, 'Matrix', tform2tmat(g));
      set(findobj(h, 'Tag', 'BearingTransformation'), 'Matrix', tform2tmat(tform(obj, q)));
      
    end
    
  end
  
end
