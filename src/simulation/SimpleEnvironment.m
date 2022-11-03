classdef SimpleEnvironment < Environment
  %% SIMPLEENVIRONMENT
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Callback = @(ngn, tree, q, qdot) zeros(6, tree.NumBody, size(q, 2));
    
  end
  
  
  
  %% CONSTRUCTOR METHPDS
  methods
    
    function obj = SimpleEnvironment(varargin)
      %% SIMPLEENVIRONMENT
      
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% FINAL IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function Fext = externalForcesImpl(obj, q, qdot)
      %% EXTERNALFORCESIMPL
      
      
      Fext = obj.Callback(obj.Simulator, obj.Simulator.Tree, q, qdot);
      
    end
    
  end
  
end
