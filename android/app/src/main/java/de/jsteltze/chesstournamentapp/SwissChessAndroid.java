package de.jsteltze.chesstournamentapp;

import android.app.Activity;

import androidx.annotation.Keep;

import java.io.BufferedWriter;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileWriter;
import java.io.IOException;

import javafo.api.JaVaFoApi;

@Keep
public class SwissChessAndroid {

    public static String jaVaFoApi(Activity activity, int mode, String trfFileContent) {
        try {
            File f = new File(activity.getCacheDir(), "tournament.trf");
            BufferedWriter writer = new BufferedWriter(new FileWriter(f));
            writer.write(trfFileContent);
            writer.close();
            String response = JaVaFoApi.exec(mode, new FileInputStream(f));
            f.delete();
            return response;
        } catch (IOException e) {
            return "ERROR: " + e.getMessage();
        }
    }
}