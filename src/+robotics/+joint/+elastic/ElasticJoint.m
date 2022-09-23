classdef ( Abstract , Hidden ) ElasticJoint < robotics.joint.Joint
  %% ELASTICJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = ElasticJoint(varargin)
      %% ELASTICJOINT
      
      
      
      % Call parent constructor
      obj@robotics.joint.Joint();
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
end
