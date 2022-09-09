classdef RodTestCase < robotics.joint.elastic.ElasticJointTestCase ...
    & cosseroots.joint.elastic.ElasticJointTestCase
  %% RODTESTCASE
  
  
  
  %% OBJECT PROPERTIES
  properties
    
    rod_
    
    k_
    
    q_
    
  end
  
  
  
  %% SETUP PARAMETERS FOR EACH METHOD
  properties ( MethodSetupParameter )
    
    g = { ...
        tformzero() ...
      , tformrand() ...
    }
    
    q = { ...
        @zeros ...
      , @(varargin) rand(varargin{:}) - 0.5 ...
    }
  
  end
  
  
  
  %% SETUP OF EACH TEST CLASS
  methods ( TestClassSetup)
    
    function makeRod(obj)
      %% MAKEROD
      
      
      
      obj.rod_ = cosseroots.joint.elastic.rod.Poolnoodle();
      
    end
    
  end
  
  
  
  %% SETUP OF EACH TEST METHOD
  methods ( TestMethodSetup , ParameterCombination = 'pairwise' )
    
    function makeData(obj, g, q)
      %% MAKEDATA
      
      
      
      nq_ = obj.rod_.NQ;
      
      obj.k_   = makestate('kinematics', g);
      obj.q_   = makestate('joint', q(nq_, 1));
      
    end
    
  end
  
  
  
  %% TEST METHODS
  methods ( Test )
    
    function drawRod(obj)
      %% DRAWROD
      
      
      
      draw(obj.rod_, obj.Axes, 0.0, k2tform(obj.k_), j2q(obj.q_));
      
    end
    
  end
  
end
