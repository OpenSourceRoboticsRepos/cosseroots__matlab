classdef RandomMethodTestCase < matlab.unittest.TestCase
  %% RANDOMMETHODTESTCASE
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    rngSeed
    
    rngGenerator
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RandomMethodTestCase(seed, generator)
      %% RANDOMMETHODTESTCASE
      
      
      
      % RANDOMMETHODTESTCASE(SEED)
      % RANDOMMETHODTESTCASE(SEED, GENERATOR)
      narginchk(1, 2);
      
      % RANDOMMETHODTESTCASE(SEED)
      if nargin < 2 || isempty(generator)
        generator = 'twister';
      end
      
      % Construct object
      obj@matlab.unittest.TestCase();
      
      % Set defaults
      obj.rngSeed      = seed;
      obj.rngGenerator = generator;
      
    end
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    sRng
    
  end
  
  
  
  %% SETUP OF TEST METHOD
  methods ( TestMethodSetup )
    
    function setRng(obj)
      %% SETRNG
      
      
      
      obj.sRng = rng();
      rng(obj.rngSeed, obj.rngGenerator);
      
    end
    
  end
  
  
  
  %% TEARDOWN OF TEST METHOD
  methods ( TestMethodTeardown )
    
    function resetRng(obj)
      %% RESETRNG
      
      
      
      rng(obj.sRng);
      
    end
    
  end
  
end
