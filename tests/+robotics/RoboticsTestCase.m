classdef ( Abstract ) RoboticsTestCase < matlab.unittest.TestCase ...
    & matlab.unittest.RandomClassTestCase
  %% ROBOTICSTESTCASE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RoboticsTestCase()
      %% ROBOTICSTESTCASE
      
      
      
      % Construct object
      obj@matlab.unittest.TestCase();
      obj@matlab.unittest.RandomClassTestCase(41, 'twister');
      
    end
    
  end
  
end
