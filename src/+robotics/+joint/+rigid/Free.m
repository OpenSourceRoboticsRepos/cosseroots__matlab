classdef Free < robotics.joint.rigid.RigidJoint
  %% FREE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Free(varargin)
      %% FREE
      
      
      
      obj@robotics.joint.rigid.RigidJoint( ...
          'Code'  , 'F' ...
        , 'NQ'    , 4 + 3 ...
        , 'NQdot' , 3 + 3 ...
        , 'NQddot', 3 + 3 ...
        , 'S', [ ...
            1 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 1 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 1 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 1 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 1 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 1 ; ...
          ] ...
        , 'Sdot', [ ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
            0 , 0 , 0 , 0 , 0 , 0 ; ...
          ] ...
        , 'T', zeros(6, 0) ...
      );
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, q)
      %% TFORMIMPL
      
      
      
      g = q;
      
    end
    
    
    function q = initialStateImpl(obj)
      %% INITIALSTATEIMPL
      
      
      
      q = JointState(tformzero(), twistzero(), twistzero());
      
    end
    
    
    function q = randomStateImpl(obj)
      %% RANDOMSTATEIMPL
      
      
      
      q = JointState(tformrand(), twistrand(), twistrand());
      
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
