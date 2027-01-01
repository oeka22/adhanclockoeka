package android.content
interface SharedPreferences { fun contains(k:String):Boolean; fun getString(k:String,d:String?):String?; fun getInt(k:String,d:Int):Int; fun getLong(k:String,d:Long):Long; fun getBoolean(k:String,d:Boolean):Boolean; fun edit():Editor
 interface Editor { fun putString(k:String,v:String?):Editor; fun putInt(k:String,v:Int):Editor; fun putLong(k:String,v:Long):Editor; fun putBoolean(k:String,v:Boolean):Editor; fun apply() } }
class MemSP: SharedPreferences, SharedPreferences.Editor { val m=HashMap<String,Any?>()
 override fun contains(k:String)=m.containsKey(k); override fun getString(k:String,d:String?)=(m[k] as String?)?:d; override fun getInt(k:String,d:Int)=(m[k] as Int?)?:d; override fun getLong(k:String,d:Long)=(m[k] as Long?)?:d; override fun getBoolean(k:String,d:Boolean)=(m[k] as Boolean?)?:d
 override fun edit()=this; override fun putString(k:String,v:String?)=also{m[k]=v}; override fun putInt(k:String,v:Int)=also{m[k]=v}; override fun putLong(k:String,v:Long)=also{m[k]=v}; override fun putBoolean(k:String,v:Boolean)=also{m[k]=v}; override fun apply(){} }
class Context { val sp=MemSP(); val applicationContext get()=this; val packageName="com.oeka.adhanclock"; fun getSharedPreferences(n:String,m:Int):SharedPreferences=sp; companion object{const val MODE_PRIVATE=0} }
