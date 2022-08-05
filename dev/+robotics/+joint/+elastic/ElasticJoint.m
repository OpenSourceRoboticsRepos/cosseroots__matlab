classdef ElasticJoint < robotics.joint.Joint
  %% ELASTICJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = ElasticJoint(varargin)
      %% ELASTICJOINT
      
      
      
      % Parse arguments
      [args, pargs] = robotics.joint.elastic.ElasticJoint.parse( ...
          robotics.joint.elastic.ElasticJoint.inputParser() ...
        , varargin{:} ....
      );
      
      % Call parent constructor
      obj@robotics.joint.Joint(pargs);
      
    end
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT
      
      
      
      s = mergestructs(struct(), struct@robotics.joint.Joint());
      
    end
    
  end
  
  
  
  %% PROTECTED STATIC METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.elastic.ElasticJoint';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
