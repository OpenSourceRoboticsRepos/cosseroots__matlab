classdef Rod < ElasticJoint
  %% ROD
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    SpectralIntegrationOptions struct = struct( ...
        'Nodes', 31 ...
    );
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = {?smms.internal.InternalAccess} )
    
    SpectralNodes (1,:) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Rod(varargin)
      %% ROD
      
      
      
      obj@ElasticJoint();
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      init(obj);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.SpectralIntegrationOptions(obj, v)
      %% SET.SPECTRALINTEGRATIONOPTIONS
      
      
      
      if ~isempty(fieldnames(v))
        v = obj.SpectralIntegrationOptions * v;
      end
      
      obj.SpectralIntegrationOptions = v;
      init(obj);
      
    end
    
  end
  
  
  
  %% MODEL METHODS
  methods ( Sealed )
    
    phi = shapefuns(obj, s)
      %% SHAPEFUNS
    
    
    [xi, xidot, xiddot] = strain(obj, s, q, qdot, qddot)
      %% STRAIN
    
    
    [vxi, vxidot, vxiddot] = tangentStrain(obj, s, vq, vqdot, vqddot)
      %% TANGENTSTRAIN
    
  end
  
  
  
  %% INTERNAL CONCRETE METHODS
  methods ( Access = protected )
    
    function initImpl(obj)
      %% INITIMPL
      
      
      
      nn = obj.SpectralIntegrationOptions.Nodes;
      
      obj.SpectralNodes = flip(chebpts2(nn - 1, [ 0.0 , 1.0 ]), 2);
      
    end
    
  end
  
  
  
  %% FINAL KINEMATICS METHODS
  methods ( Sealed )
    
    [g, eta, etadot] = forwardImpl(obj, q, qdot, qddot)
      %% FORWARDIMPL
    
    
    [F0, Qa] = backwardImpl(obj, q, qdot, qddot, F1)
      %% BACKWARDIMPL
    
    
    [vzeta, veta, vetadot] = tangentForwardImpl(obj, q, qdot, qddot, vq, vqdot, vqddot)
      %% TANGENTFORWARDIMPL
    
    
    [vF0, vQa] = tangentBackwardImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1)
      %% TANGENTBACKWARDIMPL
      
      
  end
  
  
  
  %% INTERNAL ODE METHODS
  methods ( Access = protected )
    
    function [A, b] = odeForward(obj, s, k, d, p)
      %% ODEFORWARD
    end
    
    
    function [A, b] = odeBackward(obj, s, k, d, p)
      %% ODEBACKWARD
    end
    
    
    function [A, b] = odeReconstruction(obj, s, k, d, p)
      %% ODERECONSTRUCTION
    end
    
    
    function [A, b] = odeTform(obj, s, k, d, p)
      %% ODETFORM
    end
    
    
    function [A, b] = odeQ(obj, s, k, d, p)
      %% ODEQ
    end
    
    
    function [A, b] = odeR(obj, s, k, d, p)
      %% ODER
    end
    
    
    function [A, b] = odeEta(obj, s, k, d, p)
      %% ODEETA
    end
    
    
    function [A, b] = odeEtadot(obj, s, k, d, p)
      %% ODEETADOT
    end
    
    
    function [A, b] = odeLambda(obj, s, k, d, p)
      %% ODELAMBDA
    end
    
    
    function [A, b] = odeQa(obj, s, k, d, p)
      %% ODEQA
    end
    
    
    function [A, b] = odeTangentForward(obj, s, k, d, vk, vd, p)
      %% ODETANGENTFORWARD
    end
    
    
    function [A, b] = odeTangentBackward(obj, s, k, d, vk, vd, p)
      %% ODETANGENTBACKWARD
    end
    
    
    function [A, b] = odeTangentReconstruction(obj, s, k, d, vk, vd, p)
      %% ODETANGENTRECONSTRUCTION
    end
    
    
    function [A, b] = odeTangentZeta(obj, s, k, d, vk, vd, p)
      %% ODETANGENTZETA
    end
    
    
    function [A, b] = odeTangentEta(obj, s, k, d, vk, vd, p)
      %% ODETANGENTETA
    end
    
    
    function [A, b] = odeTangentEtadot(obj, s, k, d, vk, vd, p)
      %% ODETANGENTETADOT
    end
    
    
    function [A, b] = odeTangentLambda(obj, s, k, d, vk, vd, p)
      %% ODETANGENTLAMBDA
    end
    
    
    function [A, b] = odeTangentQa(obj, s, k, d, vk, vd, p)
      %% ODETANGENTQA
    end
    
  end
  
end
