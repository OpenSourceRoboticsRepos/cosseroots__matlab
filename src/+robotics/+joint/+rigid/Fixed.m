classdef Fixed < robotics.joint.rigid.RigidJoint
  %% FIXED
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Fixed(varargin)
      %% FIXED
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'Code'  , 'X' ...
        , 'NQ'    , 0 + 0 ...
        , 'NQdot' , 0 + 0 ...
        , 'NQddot', 0 + 0 ...
        , 'Q0'    , robotics.state.joint(zeros(0, 1), zeros(0, 1), zeros(0, 1)) ...
      );
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = tformzero();
      
    end
    
    
    function h = drawImpl(obj, ax, t, g, q)
      %% DRAWIMPL
      
      
      
      h = hggroup(ax, 'Tag', obj.Code);
      
    end
    
    
    function redrawImpl(obj, h, t, g, q)
      %% REDRAWIMPL
      
      
      
    end
    
  end
  
end
