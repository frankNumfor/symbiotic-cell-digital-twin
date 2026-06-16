MODULE Module1
    CONST robtarget Target_70:=[[1268.33418857,15.426838696,1664.516351748],[0.011170617,-0.000000166,-0.999937607,0.000000037],[-1,-3,1,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_90:=[[170.81467535,1069.339014194,1211.096023636],[0.011170604,-0.00000074,-0.999937607,0.000000156],[0,-2,2,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_10:=[[171.09158317,1069.339026404,1091.521972877],[0.011170563,-0.000000651,-0.999937607,0.000000138],[0,-2,2,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_60:=[[1255.157919385,10.854137439,1114.212961766],[0.011170549,-0.000000164,-0.999937607,0.000000117],[-1,-3,1,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_20:=[[1268.629503058,10.435997441,882.451365519],[0.011170546,-0.000000288,-0.999937608,0.000000253],[-1,-3,1,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_30:=[[1221.560481927,11.640835909,882.611344605],[0.011171083,0.000000038,-0.999937602,-0.000000266],[-1,-3,1,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_40:=[[1329.011598342,17.606908627,898.70794804],[0.011171113,-0.000000219,-0.999937601,-0.000000346],[-1,-3,1,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_50:=[[1280.462570536,10.677115632,922.66255277],[0.011170501,-0.000000142,-0.999937608,0.000000271],[-1,-3,1,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_100:=[[998.310399642,10.854163,1114.212989683],[0.01117053,-0.000000135,-0.999937608,0.000000059],[0,-2,2,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_110:=[[1124.34804712,10.854159384,832.86142653],[0.253260308,-0.000000625,0.967398169,-0.000000219],[0,-3,2,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Home:=[[1268.33418857,15.426838696,1664.516351748],[0.011170617,-0.000000166,-0.999937607,0.000000037],[-1,-3,1,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    CONST robtarget Target_120:=[[1124.348047413,10.854157396,1095.610030077],[0.253260308,-0.00000062,0.967398168,-0.000000231],[0,-3,2,1],[9E+09,9E+09,9E+09,9E+09,9E+09,9E+09]];
    
    
    PROC main()
    VAR num counter := 0;
    
    WHILE TRUE DO
        ! Wait until a signal says an object is ready on the conveyor
        WaitUntil in0=1;
        
        ! Increment counter and call the appropriate function
        counter := counter + 1;
        
        IF counter = 1 THEN
            bottom;
        ELSEIF counter = 2 THEN
            cylinder1;
        ELSEIF counter = 3 THEN
            cylinder2;
        ELSEIF counter = 4 THEN
            top;
            counter := 0;
        ENDIF
        ! Wait until the start signal resets before next cycle
        WaitDI in0,0;
    ENDWHILE
ENDPROC
    
    PROC bottom()
        
        MoveL Home,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_90,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_10,v1000,z100,tool0\WObj:=wobj0;
        ! Close the gripper 
        WaitTime 1;
        SetDO out1,1;
        WaitTime 1;
        
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_20,v1000,z100,tool0\WObj:=wobj0;
        ! Release the gripper
        WaitTime 1;
        SetDO out1,0;
        WaitTime 1;
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        WaitTime 1;
    ENDPROC
    
    PROC cylinder1()
        MoveL Target_90,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_10,v1000,z100,tool0\WObj:=wobj0;
        WaitTime 1;
        ! Close the gripper 
        SetDO out1,1;
        WaitTime 1;
        
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_30,v1000,z100,tool0\WObj:=wobj0;
        ! Release the gripper
        WaitTime 1;
        SetDO out1,0;
        WaitTime 1;
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        WaitTime 1;
        
    ENDPROC
    
    PROC cylinder2()
        MoveL Target_90,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_10,v1000,z100,tool0\WObj:=wobj0;
        ! Close the gripper
        WaitTime 1;
        WaitTime 1;
        SetDO out1,1;
        WaitTime 1;
        
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_40,v1000,z100,tool0\WObj:=wobj0;
        ! Release the gripper
        WaitTime 1;
        SetDO out1,0;
        WaitTime 1;
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        WaitTime 1;
        
        
    ENDPROC

    PROC top()
        MoveL Target_90,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_10,v1000,z100,tool0\WObj:=wobj0;
        ! Close the gripper
        WaitTime 1;
        SetDO out1,1;
        WaitTime 1;
        
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_50,v1000,z100,tool0\WObj:=wobj0;
        ! Release the gripper
        WaitTime 1;
        SetDO out1,0;
        
        ! Pickup assembly
        WaitTime 1;
        MoveL Target_60,v1000,z100,tool0\WObj:=wobj0;
        WaitTime 1; 
        
        SetDO out0,1;
        WaitTime 1;
        SetDO out0,0;
        
        SetDO out2,1;
        WaitTime 1;
        SetDO out2,0;
        WaitTime 1;
        
        MoveL Target_50,v1000,z100,tool0\WObj:=wobj0;
        SetDO out1,1;
        WaitTime 1;
        
       !Move to drop point
       
        MoveL Home,v1000,z100,tool0\WObj:=wobj0;
        MoveL Target_90,v1000,z100,tool0\WObj:=wobj0;
        
        WaitTime 1;
        SetDO out1,0;
        MoveL Home,v1000,z100,tool0\WObj:=wobj0;
        
        
    ENDPROC    
  
    
ENDMODULE