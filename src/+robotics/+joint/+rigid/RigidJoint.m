classdef RigidJoint < robotics.joint.Joint
  %% RIGIDJOINT
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % Joint space matrix
    S (6,:)
    
    % Time-derivative of joint-space matrix
    Sdot (6,:)
    
    % Force space matrix
    T (6,:)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidJoint(varargin)
      %% RIGIDJOINT
      
      
      
      % Construct object
      obj@robotics.joint.Joint();
      
      % Set defaults
      set( ...
          obj ...
        , 'S'   , zeros(6, 0) ...
        , 'Sdot', zeros(6, 0) ....
        , 'T'   , eye(6, 6) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods ( Sealed )
    
    function g = tform(obj, q)
      %% TFORM
      
      
      
      % Backwards compatability
      if isstruct(q)
        q = q.q;
      end
      
      % Call specific joint implementation to obtain its transformation matrix
      g = tformImpl(obj, q);
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Access = protected )
    
    function g = tformImpl(obj, ~)
      %% TFORMIMPL
      
      
      
      g = tformunit();
      
    end
    
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      
      % DRAW(OBJ, T, G, Q)
      n = 3;
      
    end
    
  end
  
end
