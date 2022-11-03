classdef ( Abstract ) Environment < smms.internal.Base
  %% ENVIRONMENT
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    % Active simulation engine
    Simulator
    
  end
  
  
  
  %% FINAL ENVIRONMENT METHODS
  methods ( Sealed )
    
    function Fext = externalForces(obj, q, qdot)
      %% EXTERNALFORCES
      
      
      setup(obj);
      
      Fext = externalForcesImpl(obj, q, qdot);
      
    end
    
    
    function qad = jointActuation(obj, varargin)
      %% JOINTACTUATION
      
      
      % JOINTACTUATION(OBJ, Q)
      % JOINTACTUATION(OBJ, Q, QDOT)
      % JOINTACTUATION(OBJ, Q, QDOT, QDDOT)
      narginchk(2, 4);
      
      % JOINTACTUATION(___)
      % QAD = JOINTACTUATION(___)
      nargoutchk(0, 1);
      
      setup(obj);
      
      qad = jointActuationImpl(obj, q, qdot, qddot);
      
    end
    
    
    function [qad, vqad] = tangentJointActuation(obj, varargin)
      %% TANGENTJOINTACTUATION
      
      
      % TANGENTJOINTACTUATION(OBJ, Q, QDOT, QDDOT, VQ)
      % TANGENTJOINTACTUATION(OBJ, Q, QDOT, QDDOT, VQ, VQDOT)
      % TANGENTJOINTACTUATION(OBJ, Q, QDOT, QDDOT, VQ, VQDOT, VQDDOT)
      narginchk(5, 7);
      
      % [QAD, VQAD] = TANGENTJOINTACTUATION(___)
      nargoutchk(2, 2);
      
      setup(obj);
      
      [qad, vqad] = tangentJointActuationImpl(obj, varargin{:});
      
    end
    
  end
  
  
  
  %% IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function Fext = externalForcesImpl(obj, q, ~)
      %% EXTERNALFORCESIMPL
      
      
      % No external forces
      Fext = zeros(6, obj.Simulator.Tree.NumBody, size(q, 2));
      
    end
    
    
    function qad = jointActuationImpl(obj, q, ~, ~)
      %% JOINTACTUATIONIMPL
      
      
      % Number of...
      nv = obj.Simulator.Tree.VelocityNumber;
      nt = size(q, 2);
      
      % No joint actuation
      qad  = zeros(nv, nt);
      
    end
    
    
    function [qad, vqad] = tangentJointActuationImpl(obj, q, ~, ~, ~, ~, ~)
      %% TANGENTJOINTACTUATIONIMPL
      
      
      % Number of...
      nv = obj.Simulator.Tree.VelocityNumber;
      nt = size(q, 2);
      
      % No joint actuation
      qad  = zeros(nv, nt);
      % Thus also no tangent joint actuation
      vqad = zeros(nv, nv, nt);
      
    end
    
  end
  
end
