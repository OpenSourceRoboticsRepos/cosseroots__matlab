classdef ( Abstract ) VizTestCase < matlab.unittest.TestCase ...
    & matlab.unittest.RandomClassTestCase
  %% VIZTESTCASE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = VizTestCase()
      %% VIZTESTCASE
      
      
      
      obj@matlab.unittest.TestCase();
      obj@matlab.unittest.RandomClassTestCase(37, 'twister');
      
    end
    
  end
  
end
